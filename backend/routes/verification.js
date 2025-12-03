const express = require('express');
const router = express.Router();
const verifyController = require('../controllers/verification');

router.post('/api/auth/send-verification', verifyController.sendVerification);
//router.post('/api/auth/verify-code', verifyController.verify.verifyCode);

module.exports = router;
