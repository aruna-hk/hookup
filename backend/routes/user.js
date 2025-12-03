const express = require('express');
const router = express.Router();
const jwt = require('jsonwebtoken');
const User = require('../models/userModel');

router.get('/:userId', async (req, res) => {
  try {
    // JWT auth
    const authHeader = req.headers.authorization || req.headers.Authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Missing or invalid Authorization header' });
    }
    const token = authHeader.split(' ')[1];
    let decoded;
    try {
      decoded = jwt.verify(token, process.env.JWT_SECRET || 'hk$$caspb');
    } catch (e) {
      return res.status(401).json({ error: 'Invalid or expired token' });
    }

    // Fetch user profile
    console.log(`*****${req.params.userId}********`);
    const doc = await User.findById(req.params.userId).lean();
    console.log("*************");
    console.log(doc);
    if (!doc) return res.status(404).json({ error: 'User not found' });

    // Always remove sensitive fields
    delete doc.password;
    delete doc.fcmToken;

    // Calculate/display age
    let age = '';
    if (doc.dob) {
      const birth = new Date(doc.dob);
      const now = new Date();
      age = now.getFullYear() - birth.getFullYear();
      if (
        now.getMonth() < birth.getMonth() ||
        (now.getMonth() === birth.getMonth() && now.getDate() < birth.getDate())
      ) {
        age--;
      }
      age = age.toString();
    }

    // If viewing own profile, return with private fields
    const isOwner = decoded.id === req.params.userId || decoded._id === req.params.userId;
    if (isOwner) {
      return res.json({
        id: doc._id,
        name: doc.name,
        email: doc.email,
        phone: doc.phone,
        nationality: doc.nationality,
        location: doc.location,
        dob: doc.dob,
        age,
        gender: doc.gender,
        about: doc.about,
        lookingFor: doc.lookingFor,
        agePreference: doc.agePreference,
        zone: doc.zone,
        hobbiesDesc: doc.hobbiesDesc,
        hobbies: doc.selectedHobbies,
        interestsDesc: doc.interestsDesc,
        interests: doc.selectedInterests,
        gallery: doc.gallery,
        //approved: doc.approved,
        createdAt: doc.createdAt,
        // Optionally add more private fields here
      });
    }

    // If viewing someone else, restrict to public fields only
    return res.json({
      id: doc._id,
      name: doc.name,
      nationality: doc.nationality,
      location: doc.location,
      age,
      gender: doc.gender,
      about: doc.about,
      lookingFor: doc.lookingFor,
      zone: doc.zone,
      hobbiesDesc: doc.hobbiesDesc,
      hobbies: doc.selectedHobbies,
      interestsDesc: doc.interestsDesc,
      interests: doc.selectedInterests,
      gallery: doc.gallery,
      // Optionally only public fields
    });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

module.exports = router;
