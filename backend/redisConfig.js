const { createClient } = require('redis');

// General purpose Redis client
const redisClient = createClient({
  url: process.env.REDIS_URL || 'redis://localhost:6379',
});

// Pub/Sub subscriber client (dedicated for subscriptions)
const redisSubscriber = createClient({
  url: process.env.REDIS_URL || 'redis://localhost:6379',
});

// Auth-specific Redis client (for session/JWT management, etc.)
const redisAuthClient = createClient({
  url: process.env.REDIS_URL || 'redis://localhost:6379',
});

// Handle errors for all clients
[redisClient, redisSubscriber, redisAuthClient].forEach(client => {
  client.on('error', (err) => console.error('Redis Client Error', err));
});

// Function to connect all clients asynchronously
async function connectAllRedisClients() {
  if (!redisClient.isOpen) await redisClient.connect();
  if (!redisSubscriber.isOpen) await redisSubscriber.connect();
  if (!redisAuthClient.isOpen) await redisAuthClient.connect();
}

// Export clients and connect function
module.exports = {
  redisClient,
  redisSubscriber,
  redisAuthClient,
  connectAllRedisClients,
};
