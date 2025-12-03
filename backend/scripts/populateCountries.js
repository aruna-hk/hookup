const mongoose = require('mongoose');
const Country = require('../models/Country');

// Connect to MongoDB (Update with your URI as needed)
const mongoUri = process.env.MONGO_URI || 'mongodb://localhost:27017/caspblove';
mongoose.connect(mongoUri);

const countries = [
  {
    name: 'Kenya',
    code: '+254',
    flag: '🇰🇪',
    coordinates: { lat: -1.286389, lng: 36.817223 }, // Nairobi
  },
  {
    name: 'Uganda',
    code: '+256',
    flag: '🇺🇬',
    coordinates: { lat: 0.347596, lng: 32.582520 }, // Kampala
  },
  {
    name: 'Tanzania',
    code: '+255',
    flag: '🇹🇿',
    coordinates: { lat: -6.792354, lng: 39.208328 }, // Dar Es Salaam
  },
  {
    name: 'Nigeria',
    code: '+234',
    flag: '🇳🇬',
    coordinates: { lat: 9.05785, lng: 7.49508 }, // Abuja
  },
  {
    name: 'South Africa',
    code: '+27',
    flag: '🇿🇦',
    coordinates: { lat: -25.746111, lng: 28.188056 }, // Pretoria
  },
  {
    name: 'Morocco',
    code: '+212',
    flag: '🇲🇦',
    coordinates: { lat: 33.97159, lng: -6.84981 }, // Rabat
  },
  {
    name: 'United Kingdom',
    code: '+44',
    flag: '🇬🇧',
    coordinates: { lat: 51.507351, lng: -0.127758 }, // London
  },
  {
    name: 'United States',
    code: '+1',
    flag: '🇺🇸',
    coordinates: { lat: 38.897957, lng: -77.036560 }, // Washington D.C.
  },
];

async function main() {
  try {
    for (const country of countries) {
      await Country.updateOne(
        { name: country.name },
        { $set: country },
        { upsert: true }
      );
      console.log(`Upserted country: ${country.name}`);
    }
  } catch (error) {
    console.error(error);
  } finally {
    mongoose.disconnect();
    console.log('DB disconnected.');
  }
}

main();
