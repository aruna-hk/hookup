const bcrypt = require('bcryptjs');
const jwt = require("jsonwebtoken");
const redis = require('redis');
const path = require('path');
const fs = require('fs');
//const admin = require('../firebase');
const User = require('../models/userModel');

//const sendLoginCode = require('../utils/sendLoginCode'); // Your SMS utility

// Example: JWT secret and expiry
const JWT_SECRET = process.env.JWT_SECRET || "hk$$caspb";
const JWT_EXPIRES_IN = "7d";

// Helper: Generate JWT
function generateToken(user) {
  return jwt.sign(
    { id: user._id, email: user.email, phone: user.phone },
    JWT_SECRET,
    { expiresIn: JWT_EXPIRES_IN }
  );
}

// Helper: Normalize phone with country code
function normalizePhone(phone, code) {
  // code: "+254", phone: "712345678" => "+254712345678"
  if (!phone.startsWith('+')) {
    return `${code}${phone}`.replace(/[\s\-]/g, '');
  }
  return phone.replace(/[\s\-]/g, '');
}


//login controller
exports.register = async (req, res) => {
  console.log("register request .....")
  try {
    // Parse form data (fields and files)
    // Assume you are using a middleware like multer for file uploads
    // e.g. req.files.gallery is array of image files, req.body has form fields
    console.log(req.body)

    const {
      name,
      email,
      phone,
      password,
      nationality,
      location,
      dob,
      gender,
      about,
      lookingFor,
      agePreference,
      zone,
      hobbiesDesc,
      selectedHobbies,
      interestsDesc,
      selectedInterests,
    } = req.body;

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 12);

    // Organize gallery URLs
    let gallery = [];
    if (req.files && req.files.gallery && Array.isArray(req.files.gallery)) {
      gallery = req.files.gallery.map(f =>
        // Save as relative path from project root, e.g.: /uploads/users/<email>/<filename>
        `/uploads/users/${email.replace(/[^\w.-]/g, '_')}/${f.filename}`
      );
    }
    // Prepare user document
    const user = new User({
      name,
      email,
      phone,
      password: hashedPassword,
      nationality,
      location,
      dob,
      gender,
      about,
      lookingFor: JSON.parse(lookingFor),
      agePreference: agePreference,
      zone,
      hobbiesDesc,
      selectedHobbies: Array.isArray(selectedHobbies) ? selectedHobbies : (selectedHobbies ? [selectedHobbies] : []),
      interestsDesc,
      selectedInterests: Array.isArray(selectedInterests) ? selectedInterests : (selectedInterests ? [selectedInterests] : []),
      gallery,
      approved: false // default
    });

    await user.save();

    res.status(201).json({
      message: 'User registered successfully!',
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        gallery: user.gallery,
      }
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Registration failed.", error: err.message });
  }
};

async function findExistingUserToken(userEmail) {
  /*
  try {
    const jwtKeys = await redisClient.keys('jwt:*');
    for (const key of jwtKeys) {
      const userData = await redisClient.get(key);
      if (userData) {
        const parsedData = JSON.parse(userData);
        if (parsedData.email === userEmail) {
          const token = key.substring(4);
          return token;
        }
      }
    }
    
    return null;
  } catch (error) {
    return null;
  }
  */
}


// Main login controller
exports.login = async (req, res) => {
  console.log("login request..........")
  try {
   console.log(req.body)
    const { email, password, phone, code, countryCode, loginCode } = req.body;
    // 1. Email + password
    if (email && password) {
      const user = await User.findOne({ email: email.trim().toLowerCase() });
      console.log(user)
      if (!user) return res.status(400).json({ message: 'Invalid credentials' });

      const match = await bcrypt.compare(password, user.password);
      console.log(email, password);
      if (!match) return res.status(400).json({ message: 'Invalid credentials' });
      const token = generateToken(user);
      return res.json({ name: user.name, email:user.email, phone:user.phone, nationality:user.nationality,mongoId:String(user._id), token: token });
    }
    // 2. Phone + password
    if (phone && password) {
      let normalizedPhone = phone;
      if (countryCode && !phone.startsWith('+')) {
        normalizedPhone = normalizePhone(phone, countryCode);
      }
      const user = await User.findOne({ phone: normalizedPhone });
      if (!user) return res.status(400).json({ message: 'Invalid credentials' });

      const match = await bcrypt.compare(password, user.password);
      if (!match) return res.status(400).json({ message: 'Invalid credentials' });

      const token = generateToken(user);
      return res.json({ user, token });
    }
    // 3. Phone + login code (OTP/forgot password flow)
    if (phone && loginCode) {
      let normalizedPhone = phone;
      if (countryCode && !phone.startsWith('+')) {
        normalizedPhone = normalizePhone(phone, countryCode);
      }
      const user = await User.findOne({ phone: normalizedPhone });
      if (!user) {
              console.log("............login error")
	      return res.status(400).json({ message: 'Invalid credentials' });
      }
      // You should have saved the OTP/login code somewhere (e.g., user.loginCode, or in a cache like Redis)
      const validCode = code || loginCode;
      if (!user.loginCode || user.loginCode !== validCode) {
        console.log("............login error")
        return res.status(400).json({ message: 'Invalid code' });
      }
      // Optionally: clear the code so it can't be reused
      user.loginCode = null;
      await user.save();

      const token = generateToken(user);
      console.log("............login success")
      return res.json({ user, token });
    }

    return res.status(400).json({ message: 'Missing credentials' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error' });
  }
};

exports.getTransporters = async (req, res) => {
  /*
  transporters = await User.find({approved: true})
  */
  return res.status(200).json("hello");
}
