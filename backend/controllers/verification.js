const redis = require('redis');
const nodemailer = require('nodemailer');
const axios = require('axios');
const { promisify } = require('util'); // Used for code generation
const Redis = require('ioredis');
const redisClient = new Redis(process.env.REDIS_URL || 'redis://127.0.0.1:6379');

redisClient.on('error', (err) => console.log('Redis Client Error', err));
console.log('Redis client connected.');

const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS,
    },
});

// --- Helper Function ---
/**
 * Generates a random 6-digit code.
 * @returns {string} The 6-digit code.
 */
const generateCode = () => {
    return Math.floor(100000 + Math.random() * 900000).toString();
};

// --- WhatsApp send function ---
/**
 * Sends a verification code via WhatsApp using Meta Cloud API.
 * @param {string} recipientPhone - Recipient phone number in international format (e.g., "25471426XXXX")
 * @param {string} code - Verification code to send
 */
async function sendWhatsAppVerificationCode(recipientPhone, code) {
    const url = `https://graph.facebook.com/v18.0/${process.env.WHATSAPP_PHONE_ID}/messages`;

    // WhatsApp expects phone without '+'
    const toPhone = recipientPhone.replace(/^\+/, '');
    const token = process.env.WHATSAPP_TOKEN;

    try {
        const response = await axios.post(url, {
            messaging_product: "whatsapp",
            to: toPhone,
            type: "text",
            text: { body: `Your Caspbhookup verification code is: ${code}. It expires in 30 minutes.` }
        }, {
            headers: {
                "Authorization": `Bearer ${token}`,
                "Content-Type": "application/json"
            }
        });
        console.log(`📱 WhatsApp message sent to ${recipientPhone}`);
        return response.data;
    } catch (error) {
        console.error('WhatsApp API Error:', error.response ? error.response.data : error.message);
        throw new Error('Failed to send WhatsApp message.');
    }
}

// --- Controller Function ---

exports.sendVerification = async (req, res) => {
    const { phone, email } = req.body;

    if (!phone || !email) {
        return res.status(400).json({ message: 'Phone and email are required.' });
    }

    try {
        // 1. Generate unique 6-digit codes
        const smsCode = generateCode();
        const emailCode = generateCode();
        const contactKey = `${phone}:${email}`;
        
        // 2. Store codes in Redis with a 30-minute expiration
        const REDIS_EXPIRATION_SECONDS = 30 * 60;
        const verificationData = JSON.stringify({ smsCode, emailCode });

        await redisClient.set(contactKey, verificationData, 'EX', REDIS_EXPIRATION_SECONDS);

        console.log(`🔑 Verification codes stored for ${contactKey}. WhatsApp: ${smsCode}, Email: ${emailCode}`);

        // 3. Send WhatsApp message
        await sendWhatsAppVerificationCode(phone, smsCode);

        // 4. Send Email using Nodemailer
        const mailOptions = {
            from: process.env.EMAIL_USER,
            to: email,
            subject: 'Your Account Verification Code',
            text: `Your verification code for email is: ${emailCode}. It expires in 30 minutes.`,
            html: `<h1>Account Verification</h1>
                   <p>Your verification code for email is: <strong>${emailCode}</strong>.</p>
                   <p>This code will expire in 30 minutes.</p>`,
        };

        await transporter.sendMail(mailOptions);
        console.log(`📧 Email sent to ${email}`);

        // 5. Respond to the client
        return res.status(200).json({
            message: 'Verification codes sent successfully via WhatsApp and Email.',
            // DO NOT return the codes to the frontend
        });

    } catch (error) {
        console.error('❌ Verification Error:', error);

        let errorMessage = 'Failed to send verification codes.';
        if (error.message && error.message.includes('WhatsApp')) {
            errorMessage += ' (WhatsApp delivery issue)';
        } else if (error.command === 'SET') {
            errorMessage = 'Database error: Could not store verification data.';
        }

        // Return a generic server error to the frontend
        return res.status(500).json({ 
            message: errorMessage,
            error: process.env.NODE_ENV === 'development' ? error.message : undefined 
        });
    }
};
