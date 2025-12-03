const express = require('express');
const router = express.Router();
const adminController = require('../controllers/adminController');

router.get('/pending-users', adminController.getPendingUsers);

// GET /api/admins - Get all admins (for frontend to refresh list)
router.post('/approve', adminController.approveUser);

module.exports = router;
