/**
 * Seed script: posts multiple "signup" requests to your backend register endpoint
 * The script:
 *  - generates random users (name, email, phone, dob, gender, nationality, location, about,
 *    lookingFor, agePreference, selectedHobbies, selectedInterests, password)
 *  - downloads 4 random profile images per user from randomuser.me (matching gender when possible)
 *  - sends a multipart/form-data POST to /api/auth/register with fields that mirror your Flutter signup form
 *
 * Usage:
 *   1) npm install axios form-data @faker-js/faker
 *   2) node backend/scripts/seed-users.js
 *
 * Environment variables (optional):
 *   API_URL (default http://localhost:8000)
 *   COUNT (number of users to create, default 20)
 *
 * NOTE: adjust field names/endpoint if your backend differs.
 */

const axios = require('axios');
const FormData = require('form-data');
const { faker } = require('@faker-js/faker');
const path = require('path');
const fs = require('fs');

const API_URL = process.env.API_URL || 'http://localhost:8000';
const COUNT = parseInt(process.env.COUNT || '20', 10);

// Small country list matching the Flutter signup page
const countries = [
  { code: '+254', flag: '🇰🇪', name: 'Kenya' },
  { code: '+255', flag: '🇹🇿', name: 'Tanzania' },
  { code: '+256', flag: '🇺🇬', name: 'Uganda' },
  { code: '+1', flag: '🇺🇸', name: 'USA' },
];

const hobbyOptions = [
  'Traveling', 'Reading', 'Music', 'Dancing', 'Cooking', 'Hiking', 'Sports', 'Photography',
  'Painting', 'Gardening', 'Writing', 'Fishing', 'Cycling', 'Yoga', 'Knitting', 'Drawing', 'Chess'
];

const interestOptions = [
  'Sky diving', 'Safari', 'Surfing', 'Yoga', 'Gaming', 'Movies', 'Art', 'Technology',
  'Volunteering', 'Meditation', 'Programming', 'Fashion', 'Blogging', 'Cooking Classes', 'Board Games', 'Concerts', 'Investing'
];

const zones = ['Anywhere', 'My Country', 'within my location'];
const genders = ['male', 'female', 'nonBinary', 'other'];

/**
 * downloadImage: fetches an image and returns a Buffer and suggested filename
 */
async function downloadImage(url) {
  const res = await axios.get(url, { responseType: 'arraybuffer', timeout: 15000 });
  const ext = path.extname(url).split('?')[0] || '.jpg';
  const filename = `photo_${Date.now()}${ext}`;
  return { buffer: Buffer.from(res.data), filename };
}

/**
 * pickRandomSubset
 */
function pickRandomSubset(array, min = 1, max = null) {
  const count = max ? faker.datatype.number({ min, max }) : min;
  const arr = [...array];
  const n = Math.min(count, arr.length);
  const result = [];
  for (let i = 0; i < n; i++) {
    const idx = faker.datatype.number({ min: 0, max: arr.length - 1 });
    result.push(arr.splice(idx, 1)[0]);
  }
  return result;
}

/**
 * buildUserPayload: constructs the fields to send
 */
function buildUserPayload() {
  const gender = faker.helpers.arrayElement(['male', 'female']); // randomuser images prefer male/female
  const name = faker.name.firstName(gender === 'male' ? 'male' : 'female') + ' ' + faker.name.lastName();
  const email = faker.internet.email().toLowerCase();
  const country = faker.helpers.arrayElement(countries);
  const phoneLocal = faker.phone.number('7########'); // random local-ish number
  const phone = `${country.code}${phoneLocal}`;
  const city = faker.address.city();
  const dob = faker.date.birthdate({ min: 18, max: 60, mode: 'age' }).toISOString();
  const about = faker.lorem.sentence(8);
  const selectedHobbies = pickRandomSubset(hobbyOptions, 2, 5);
  const selectedInterests = pickRandomSubset(interestOptions, 2, 5);
  const lookingFor = faker.helpers.arrayElements(['male', 'female'], faker.datatype.number({ min: 1, max: 2 }));
  const minAge = faker.datatype.number({ min: 18, max: 28 });
  const maxAge = faker.datatype.number({ min: minAge + 2, max: Math.min(minAge + 40, 100) });
  const agePreference = { min: minAge, max: maxAge };
  const zone = faker.helpers.arrayElement(zones);
  const password = 'Password123!';

  return {
    gender,
    name,
    email,
    phone,
    country: country.name,
    city,
    dob,
    about,
    selectedHobbies,
    selectedInterests,
    lookingFor,
    agePreference,
    zone,
    password
  };
}

/**
 * createOneUser: compose form-data, attach images, send request
 */
async function createOneUser(i) {
  const payload = buildUserPayload();
  console.log(`[${i}] Creating user: ${payload.name} <${payload.email}> (${payload.gender})`);

  const form = new FormData();

  // Basic fields from your Flutter submitRegistration
  form.append('phone', payload.phone);
  form.append('email', payload.email);
  form.append('code', '0000'); // dummy code field (your backend may ignore or validate)
  form.append('emailCode', '0000');
  form.append('name', payload.name);
  form.append('dob', payload.dob);
  form.append('gender', payload.gender);
  form.append('nationality', payload.country);
  form.append('location', payload.city);
  form.append('about', payload.about);
  form.append('zone', payload.zone);
  form.append('hobbiesDesc', `${payload.selectedHobbies.join(', ')}`);
  form.append('interestsDesc', `${payload.selectedInterests.join(', ')}`);
  form.append('password', payload.password);

  form.append('lookingFor', JSON.stringify(payload.lookingFor));
  form.append('agePreference', JSON.stringify(payload.agePreference));
  form.append('selectedHobbies', JSON.stringify(payload.selectedHobbies));
  form.append('selectedInterests', JSON.stringify(payload.selectedInterests));

  // download 4 profile images from randomuser.me that correspond to gender
  const genderFolder = payload.gender === 'male' ? 'men' : 'women';
  for (let j = 0; j < 4; j++) {
    // random id 0-99
    const idx = faker.datatype.number({ min: 0, max: 99 });
    const url = `https://randomuser.me/api/portraits/${genderFolder}/${idx}.jpg`;
    try {
      const { buffer, filename } = await downloadImage(url);
      // append using the same field name "gallery" (as in Flutter form)
      form.append('gallery', buffer, { filename });
    } catch (err) {
      // fallback: append a tiny placeholder buffer if download fails
      console.warn(`[${i}] image download failed (${url}): ${err.message}. Appending placeholder.`);
      const placeholder = Buffer.from(
        'R0lGODlhAQABAIAAAAAAAP///ywAAAAAAQABAAACAUwAOw==',
        'base64'
      ); // 1x1 gif
      form.append('gallery', placeholder, { filename: `placeholder-${j}.gif` });
    }
  }

  // Send
  try {
    const url = `${API_URL}/api/auth/register`;
    const headers = form.getHeaders();
    // If your backend expects any special header (like an API key), add here
    const res = await axios.post(url, form, {
      headers,
      maxBodyLength: Infinity,
      timeout: 30000
    });
    console.log(`[${i}] Created: status ${res.status} - ${payload.email}`);
    return { ok: true, data: res.data };
  } catch (err) {
    if (err.response) {
      console.error(`[${i}] Failed: status ${err.response.status} - ${JSON.stringify(err.response.data)}`);
      return { ok: false, status: err.response.status, data: err.response.data };
    } else {
      console.error(`[${i}] Error: ${err.message}`);
      return { ok: false, error: err.message };
    }
  }
}

/**
 * Main runner: sequentially create COUNT users.
 * If you prefer parallel, you can modify to run batches.
 */
(async () => {
  console.log(`Seeding ${COUNT} users to ${API_URL}/api/auth/register`);
  const results = [];
  for (let i = 1; i <= COUNT; i++) {
    // small delay to avoid hammering server
    await new Promise((r) => setTimeout(r, faker.datatype.number({ min: 200, max: 900 })));
    // create
    // eslint-disable-next-line no-await-in-loop
    const result = await createOneUser(i);
    results.push(result);
  }

  const success = results.filter((r) => r.ok).length;
  const failed = results.length - success;
  console.log(`Seeding complete. Success: ${success}, Failed: ${failed}`);
  // optionally write results to file
  fs.writeFileSync(path.join(__dirname, 'seed-results.json'), JSON.stringify({ timestamp: Date.now(), results }, null, 2));
})();
