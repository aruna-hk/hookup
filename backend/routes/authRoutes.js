const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const authController = require('../controllers/authController');

// Multer dynamic storage for gallery images based on user email
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    // Use email from fields if available
    let email = req.body.email || 'temp';
    // Sanitize email for folder name
    email = email.replace(/[^\w.-]/g, '_');
    const uploadPath = path.join(__dirname, '..', 'uploads', 'users', email);
    console.log(uploadPath);
    fs.mkdirSync(uploadPath, { recursive: true });
    cb(null, uploadPath);
  },
  filename: function (req, file, cb) {
    const uniqueName = Date.now() + '_' + file.originalname.replace(/\s/g, '_');
    cb(null, uniqueName);
  }
});
const upload = multer({ storage });

router.post(
  '/register',
  upload.fields([
    { name: 'gallery', maxCount: 4 }
  ]),
  authController.register
);

router.post(
	'/login',
	authController.login
);
module.exports = router;
