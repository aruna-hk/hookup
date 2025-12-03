const mongoose = require('mongoose');

const CountrySchema = new mongoose.Schema({
  name:          { type: String, required: true, unique: true },
  code:          { type: String, required: true }, 
  flag:          { type: String, required: true },
  coordinates: {
    lat:         { type: Number, required: true },
    lng:         { type: Number, required: true },
  },
});

module.exports = mongoose.model('Country', CountrySchema);
