/**
* WebSocket server
* listens for shipment request usin redis pub/sub system
* Send to active transporter within a specific circumference
* from pickup location(circumference is increased until transporters
* are found, also on elapse of accept time by active transporter
* another transporter is assigned the shipment
*/

//import { createRequire } from 'module';
//const require = createRequire(import.meta.url);
const redisConfig = require('./redisConfig');
const ws = require('ws');
const jwt = require('jsonwebtoken');
const url = require('url');

const verifyToken = require('./utils/verify_token');

const authenticatedClients = new Map();
const userConnections = new Map();


const wss = new ws.WebSocketServer({port: 443});

redisConfig.connectAllRedisClients().then(()=>{
 //pass or log
});

redisConfig.redisSubscriber.subscribe('shipments', async (message, channel) => {
  messageData = JSON.parse(message);
  console.log(messageData);
  sendToTransporter(messageData)
});
  
wss.on('connection', async (ws, req) => {
  console.log("*******connection request************");
  const query = url.parse(req.url, true).query;
  const token = query.token || req.headers.authorization?.replace('Bearer ', '');
  if (!token) {
    ws.send(JSON.stringify({
      type: 'error',
      message: 'Authorization required. Please provide a valid token.',
      code: 'AUTH_REQUIRED'
    }));
    ws.close(1008, 'Authorization required');
    return;
  }
  const authResult = await verifyToken.authenticateToken(token);
  if (!authResult.success) {
    ws.send(JSON.stringify({
      type: 'error',
      message: 'Invalid or expired token',
      code: 'AUTH_FAILED',
      details: authResult.error
    }));
    ws.close(1008, 'Authentication failed');
    return;
  }
  const userData = authResult.user;
  authenticatedClients.set(token, { ws, userData });
  if (userConnections.has(userData.id)) {
    console.log("user in active connections add ws to set");
  } else {
    userConnections.set(userData.id, new Set());
    ws.send(JSON.stringify({
      type: 'connection',
      message: `Welcome ${userData.name}! Connected to shipments channel.`,
      user: userData,
      timestamp: new Date().toISOString()
    }));
  }
  userConnections.get(userData.id).add(ws);
  // Handle client disconnect
  ws.on('close', () => {
    
    // Remove from authenticated clients
    authenticatedClients.delete(token);
    
    // Remove from user connections
    if (userConnections.has(userData.userId)) {
      userConnections.get(userData.userId).delete(ws);
      if (userConnections.get(userData.userId).size === 0) {
        userConnections.delete(userData.userId);
      }
    }
  });
  
  ws.on('error', (err) => {
    console.error(`WebSocket error for user ${userData.email}:`, err);
    authenticatedClients.delete(token);
    if (userConnections.has(userData.userId)) {
      userConnections.get(userData.userId).delete(ws);
    }
  });
});

async function sendToTransporter(shipment){
  if (userConnections.has(shipment.transporter)) {
    const connections = userConnections.get(shipment.transporter);
    connections.forEach((ws) => {
      if (ws.readyState == ws.OPEN) {
        ws.send(JSON.stringify(shipment));
      }
    })
  }
}
// Graceful shutdown
//process.on('SIGINT', () => {
  //shutdown redis connections
//});
