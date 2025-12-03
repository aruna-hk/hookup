const redisConfig = require('../redisConfig');
const jwt = require('jsonwebtoken');

exports.authenticateToken = async (token) => {
  try {
    const redisKey = `jwt:${token}`;
    const userData = await redisConfig.redisAuthClient.get(redisKey);
    if (!userData) {
      return { success: false, error: 'Token not found in Redis' };
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'Aa48904890plmn');
    const user = JSON.parse(userData);
    return {
      success: true, 
      user: user,
      decoded: decoded 
    };
  } catch (err) {
    return { 
      success: false, 
      error: err.message 
    };
  }
}
