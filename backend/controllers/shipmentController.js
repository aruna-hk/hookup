/**
* SHIPMENTS
* authenticateToken - check if token exists in redis(not expired and signed)
* createEmailTransport - setup email transport
* sendemailnotification - send email notification to admin on shipment request
* createShipment - createShipment using Shipment model
* assignTransporter - assign transporter
* getShipment - return all/filter shipment by id/user
*/

const redis = require('redis');
const Shipment = require('../models/Shipment');
const url = require('url');
const nodemailer = require('nodemailer');
const admin = require("../firebase");
const User = require('../models/userModel');
const { authenticateToken } = require('../utils/verify_token');

const redisClient = redis.createClient();

const { transporter } = require('../emailConfig');

const sendAdminNotification = async (shipment) => {
  try {
    //const transporter = createEmailTransporter();
    
    // Admin email configuration
    const adminEmail = 'varun.hk.me@gmail.com';//process.env.ADMIN_NOTIFICATION_EMAIL || process.env.ADMIN_EMAIL;
    const siteUrl = process.env.SITE_URL || 'http://34.18.14.157:80';
    
    // Create structured email content
    const emailHtml = `
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8" />
      <title>New Shipment Request</title>
    </head>
    <body style="font-family: Arial, sans-serif; color: #222; background: #fff; padding: 16px;">
      <h2 style="color: #006699;">New Shipment Request</h2>
      <div>
        <p><strong>Shipment ID:</strong> ${shipment._id}</p>
        <p><strong>Status:</strong> ${shipment.status}</p>
        <p><strong>Mode:</strong> ${shipment.mode}</p>
        <p><strong>Vehicle:</strong> ${shipment.vehicle}</p>
        <p><strong>Created:</strong> ${new Date(shipment.createdAt || Date.now()).toLocaleString()}</p>
        <p><strong>Pickup Location:</strong> ${shipment.from.name || ''} (${shipment.from.lat}, ${shipment.from.lng})${shipment.from.address ? `, ${shipment.from.address}` : ''}</p>
        <p><strong>Delivery Location:</strong> ${shipment.to.name || ''} (${shipment.to.lat}, ${shipment.to.lng})${shipment.to.address ? `, ${shipment.to.address}` : ''}</p>
        <p>
          <a href="${siteUrl}?shipmentId=${shipment._id}" style="color: #006699;">View Shipment Details</a>
        </p>
      </div>
      <p style="color:#888;font-size:12px;">This is an automated notification.</p>
    </body>
    </html>
    `;

    // Plain text version for email clients that don't support HTML
    const emailText = `
    NEW SHIPMENT REQUEST

    A new shipment has been created and requires transporter assignment.

    Shipment Details:
    - Shipment ID: ${shipment._id}
    - Status: ${shipment.status}
    - Mode: ${shipment.mode}
    - Vehicle: ${shipment.vehicle}
    - Created: ${new Date(shipment.createdAt || Date.now()).toLocaleString()}

    Pickup Location:
    - Name: ${shipment.from.name || 'Pickup Location'}
    - Coordinates: ${shipment.from.lat}, ${shipment.from.lng}
    ${shipment.from.address ? `- Address: ${shipment.from.address}` : ''}

    Delivery Location:
    - Name: ${shipment.to.name || 'Delivery Location'}
    - Coordinates: ${shipment.to.lat}, ${shipment.to.lng}
    ${shipment.to.address ? `- Address: ${shipment.to.address}` : ''}

    Assign Transporter: ${siteUrl}/admin/shipments/${shipment._id}
    Admin Dashboard: ${siteUrl}/admin/dashboard

    This is an automated notification from your Transport Management System.
    `;

    const mailOptions = {
      from: `"Transport System" <${process.env.ADMIN_EMAIL}>`,
      to: adminEmail,
      subject: `🚛 New Shipment Request - ${shipment.mode} (${shipment.vehicle})`,
      text: emailText,
      html: emailHtml,
      priority: 'high',
      headers: {
        'X-Priority': '1',
        'X-MSMail-Priority': 'High',
        'Importance': 'high'
      }
    };

    const result = await transporter.sendMail(mailOptions);
    console.log('Admin notification email sent successfully:', result.messageId);
    return { success: true, messageId: result.messageId };
    
  } catch (error) {
    console.error('Failed to send admin notification email:', error);
    return { success: false, error: error.message };
  }
};

exports.createShipment = async (req, res) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    const authUser = await authenticateToken(token);
    
    if (authUser.success == true) {
      const { from, to, mode, vehicle } = req.body;
      
      // Validate required fields
      if (!from || !to || !mode || !vehicle) {
        return res.status(400).json({ 
          error: 'Missing required fields: from, to, mode, vehicle' 
        });
      }

      // Validate location coordinates
      if (!from.lat || !from.lng || !to.lat || !to.lng) {
        return res.status(400).json({ 
          error: 'Invalid location coordinates provided' 
        });
      }

      const shipment = new Shipment({
        from,
        to,
        mode,
        vehicle,
        status: 'Pending Assignment',
        createdAt: new Date(),
        createdBy: authUser.user?.id || 'system', // Include user info if available
      });

      // Save shipment to database
      await shipment.save();
      
      // Publish to Redis for real-time notifications
      //redisClient.publish("shipments", JSON.stringify(shipment));//for broadcasts*
      
      // Send email notification to admin (non-blocking)
      sendAdminNotification(shipment)
        .then((emailResult) => {
          if (emailResult.success) {
            console.log('Admin email notification sent successfully');
          } else {
            console.error('Failed to send admin email notification:', emailResult.error);
          }
        })
        .catch((error) => {
          console.error('Error in admin email notification process:', error);
        });

      // Return success response immediately (don't wait for email)
      return res.status(201).json({
        success: true,
        message: 'Shipment created successfully',
        shipment: {
          id: shipment._id,
          from: shipment.from,
          to: shipment.to,
          mode: shipment.mode,
          vehicle: shipment.vehicle,
          status: shipment.status,
          createdAt: shipment.createdAt
        }
      });
      
    } else {
      return res.status(401).json({ 
        error: 'Authentication required',
        code: 'AUTH_FAILED'
      });
    }
    
  } catch (error) {
    console.error('Error in createShipment:', error);
    return res.status(500).json({ 
      error: 'Internal server error', 
      message: error.message 
    });
  }
};


function convertDataValuesToStrings(data){
	if (!data) return {};
	return Object.fromEntries(
		Object.entries(data).map(([k,v]) => [k, String(v)])
	);
}

async function sendNotificationToUser(userId, title, body, data) {
  const user = await User.findById(userId);
  if (!user || !user.fcmToken) return;
  _data = {}
  _data.fromlocation = `${data.from.lat} ${data.from.lng}`;
  _data.tolocation = `${data.to.lat} ${data.to.lng}`;
  _data.cost = `${data.transportCost}`
  _data.id = `${data._id}`

  
  const message = {
    notification: {
      title,
      body
    },
    data: _data,
    token: user.fcmToken
  };

  try {
    await admin.messaging().send(message);
  } catch (e) {
    console.error("Push failed", e);
  }
}



// Assign a shipment to a transporter
exports.assignTransporter = async (req, res) => {
  console.log("transporter assignment and push notifications");
  try {
    const { shipmentId, transporterId, cost } = req.body;
    	
    const transporter = await User.findById(transporterId);
    if (!transporter) {
      return res.status(404).json({ message: 'Transporter not found' });
    }

    const shipment = await Shipment.findById(shipmentId);
    if (!shipment) {
      return res.status(404).json({ message: 'Shipment not found' });
    }
    
    shipment.transporter = transporterId;
    shipment.transportCost = cost;
    shipment.status = 'Transporter Assigned';
    console.log("send notifications to user");
    sendNotificationToUser(transporterId, "New shipment", "Shipment Info", shipment);
    await shipment.save();
    try {
      await redisClient.connect();
    } catch (err) {
      //pass already connected
    }
    redisClient.publish('shipments', JSON.stringify(shipment));

    return res.status(200).json({
      message: 'Transporter assigned successfully',
      shipment,
    });

  } catch (err) {
    res.status(500).json({ message: 'Server error' });
  }
};


// Get all shipments, newest first
exports.getShipments = async (req, res) => {
  const _url = url.parse(req.url)
  try {
    const shipments = await Shipment.find().sort({ createdAt: -1 });
    res.json(shipments);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

