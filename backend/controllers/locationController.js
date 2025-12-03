/**
* keep track of transporters locations
*/
const jwt = require('jsonwebtoken');
const redisConfig = require('../redisConfig');
redisConfig.connectAllRedisClients();

exports.updateLocation = async (req, res) => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ message: 'Authorization required' });
    }
    const token = authHeader.split(' ')[1];

    const userString = await redisConfig.redisClient.get(`jwt:${token}`);
    if (!userString) {
      return res.status(401).json({ message: 'Authorization required' });
    }

    let userId;
    try {
      const decoded = jwt.verify(token, process.env.JWT_SECRET || "Aa48904890plmn");
      userId = decoded.id;
    } catch (e) {
      return res.status(401).json({ message: 'Invalid token' });
    }

    const { latitude, longitude } = req.body;
    if (typeof latitude !== 'number' || typeof longitude !== 'number') {
      return res.status(400).json({ message: 'Invalid location' });
    }

    await redisConfig.redisClient.geoAdd('transporters:location', {
      longitude,
      latitude,
      member: userId,
    });

    return res.json({ message: 'Location updated' });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Server error' });
  }
};
