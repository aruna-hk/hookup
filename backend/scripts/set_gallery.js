/**
 * Set every user's gallery to two copies of "/images/hk.jpeg".
 *
 * Usage:
 * 1) npm install --prefix backend mongoose
 * 2) Edit MONGO_URI below (or set process.env.MONGO_URI)
 * 3) node backend/scripts/set-galleries.js
 *
 * This script logs counts and shows a few sample documents after update.
 */

const mongoose = require('mongoose');

const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/caspblove'; // <-- change
const USERS_COLLECTION = 'users';
const NEW_GALLERY = ['http://localhost/images/hk.jpeg', 'http://localhost/images/hk.jpeg'];

async function main() {
  await mongoose.connect(MONGO_URI, { useNewUrlParser: true, useUnifiedTopology: true });

  console.log('Connected to MongoDB:', MONGO_URI);

  // Use raw collection to avoid model schema issues
  const db = mongoose.connection.db;
  const users = db.collection(USERS_COLLECTION);

  // Optional: preview how many docs would be modified (always all docs in this case)
  const total = await users.countDocuments({});
  console.log(`Total user documents: ${total}`);

  // Perform update
  const res = await users.updateMany(
    {}, // match all users
    { $set: { gallery: NEW_GALLERY } }
  );

  console.log(`Matched: ${res.matchedCount}, Modified: ${res.modifiedCount}`);

  // Show a few samples
  const samples = await users.find({}, { projection: { name: 1, gallery: 1 } }).limit(10).toArray();
  console.log('Sample documents after update:');
  console.dir(samples, { depth: 2 });

  await mongoose.disconnect();
  console.log('Done.');
}

main().catch(err => {
  console.error('Error:', err);
  process.exit(1);
});
