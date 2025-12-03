const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  name:   { type: String, required: true },
  email:      { type: String, required: true, unique: true },
  phone:      { type: String, required: true, unique: true },
  password:   { type: String, required: true },
  nationality:{ type: String },
  location:   { type: String },
  dob:        { type: Date },
  gender:     { type: String, enum: ["male", "female", "nonBinary", "other"] },
  about:      { type: String },
  lookingFor: [{ type: String, enum: ['male', 'female'] }],
  agePreference: {
    min: { type: Number, default: 18 },
    max: { type: Number, default: 100 },
  },
  zone:        { type: String },
  hobbiesDesc: { type: String },
  selectedHobbies:   [{ type: String }],
  interestsDesc:     { type: String },
  selectedInterests: [{ type: String }],
  gallery:     [{ type: String }], // List of image URLs
  fcmToken:    { type: String, default: null },
  approved:    { type: Boolean, default: false, required: true },
  createdAt:   { type: Date, default: Date.now },
});

module.exports = mongoose.model('User', userSchema);
