const jwt = require('jsonwebtoken');
const User = require('../models/userModel');

/**
 * Auth middleware:
 * - Accepts token in Authorization: Bearer <token> OR in req.cookies.token (if you use cookies)
 * - Verifies token using process.env.JWT_SECRET (set this in your env)
 * - Extracts a user id from the token payload (id, _id, or userId)
 * - Loads the user from DB and attaches it to req.user (without password)
 * - Returns 401 on missing/invalid token or missing user
 */
module.exports = async function auth(req, res, next) {
  try {
    const authHeader = (req.headers.authorization || req.headers.Authorization || '').trim();
    const cookieToken = req.cookies && req.cookies.token;
    let token;

    if (authHeader && authHeader.startsWith('Bearer ')) {
      token = authHeader.split(' ')[1];
    } else if (cookieToken) {
      token = cookieToken;
    }

    if (!token) {
      console.warn('Auth: no token provided');
      return res.status(401).json({ message: 'Missing authentication token' });
    }

    let payload;
    try {
      payload = jwt.verify(token, process.env.JWT_SECRET || 'hk$$caspb');
    } catch (err) {
      console.warn('Auth: token verification failed:', err.message);
      return res.status(401).json({ message: 'Invalid or expired token' });
    }

    const userId = payload.id || payload._id || payload.userId;
    if (!userId) {
      console.warn('Auth: token payload missing user id', payload);
      return res.status(401).json({ message: 'Token payload missing user identifier' });
    }

    // Load user from DB (exclude password if stored)
    const user = await User.findById(userId).select('-password').lean();
    if (!user) {
      console.warn('Auth: user not found for id', userId);
      return res.status(401).json({ message: 'User not found' });
    }

    // Attach a plain object to req.user (lean() returned plain object)
    req.user = user;

    next();
  } catch (err) {
    console.error('Auth middleware error:', err);
    res.status(500).json({ message: 'Server error in auth middleware' });
  }
};
