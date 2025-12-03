/**
 * Simple seeder that does NOT require @faker-js/faker.
 * - Uses only axios and form-data (you already installed these).
 * - Generates random-ish names/emails/phones using lightweight helpers.
 * - Downloads 4 images from randomuser.me (men/women) when possible.
 * - Posts multipart/form-data to /api/auth/register.
 *
 * Usage (from repo root):
 *   node backend/scripts/seedUsers_simple.js
 *
 * Environment:
 *   API_URL (default http://localhost:8000)
 *   COUNT (default 20)
 *
 * Adjust fields if your backend register endpoint expects different keys.
 */

const axios = require('axios');
const FormData = require('form-data');
const fs = require('fs');
const path = require('path');

const API_URL = process.env.API_URL || 'http://localhost:8000';
const COUNT = parseInt(process.env.COUNT || '20', 10);

const countries = [
  { code: '+254', flag: '🇰🇪', name: 'Kenya' },
  { code: '+255', flag: '🇹🇿', name: 'Tanzania' },
  { code: '+256', flag: '🇺🇬', name: 'Uganda' },
  { code: '+1', flag: '🇺🇸', name: 'USA' }
];

const hobbyOptions = [
  'Traveling','Reading','Music','Dancing','Cooking','Hiking','Sports','Photography',
  'Painting','Gardening','Writing','Fishing','Cycling','Yoga','Knitting','Drawing','Chess'
];

const interestOptions = [
  'Sky diving','Safari','Surfing','Yoga','Gaming','Movies','Art','Technology',
  'Volunteering','Meditation','Programming','Fashion','Blogging','Cooking Classes','Board Games','Concerts','Investing'
];

const zones = ['Anywhere','My Country','within my location'];
const genders = ['male','female'];

function randInt(min, max) {
  return Math.floor(Math.random() * (max - min + 1)) + min;
}

const firstNamesMale = ['James','John','David','Michael','Joseph','Paul','Mark','Daniel','Samuel','Peter','Kevin','Brian','Charles','Andrew','Simon'];
const firstNamesFemale = ['Mary','Patricia','Jennifer','Linda','Elizabeth','Susan','Jessica','Sarah','Karen','Nancy','Lisa','Margaret','Sandra','Ashley','Kimberly'];
const lastNames = ['Smith','Johnson','Brown','Williams','Jones','Miller','Davis','Garcia','Rodriguez','Wilson','Anderson','Thomas','Taylor','Moore','Jackson'];

function pick(arr) {
  return arr[randInt(0, arr.length - 1)];
}

function randomName(gender) {
  const first = gender === 'male' ? pick(firstNamesMale) : pick(firstNamesFemale);
  const last = pick(lastNames);
  return `${first} ${last}`;
}

function randomEmail(name) {
  const safe = name.toLowerCase().replace(/[^a-z0-9]+/g, '.').replace(/(^\.|\.$)/g, '');
  const domain = ['example.com','mailinator.com','testmail.com','example.org'][randInt(0,3)];
  return `${safe}${randInt(10,999)}@${domain}`;
}

function randomPhone(countryCode) {
  // simple local number generator
  const n = randInt(10000000, 99999999);
  return `${countryCode}${n}`;
}

function pickRandomSubset(arr, min = 1, max = 4) {
  const c = randInt(min, Math.min(max, arr.length));
  const copy = arr.slice();
  const out = [];
  for (let i = 0; i < c; i++) {
    const idx = randInt(0, copy.length - 1);
    out.push(copy.splice(idx, 1)[0]);
  }
  return out;
}

async function downloadImage(url) {
  const res = await axios.get(url, { responseType: 'arraybuffer', timeout: 15000 });
  const ext = path.extname(url).split('?')[0] || '.jpg';
  const filename = `photo_${Date.now()}${ext}`;
  return { buffer: Buffer.from(res.data), filename };
}

function buildPayload() {
  const gender = pick(genders);
  const name = randomName(gender);
  const country = pick(countries);
  const email = randomEmail(name);
  const phone = randomPhone(country.code);
  const city = ['Nairobi','Kisumu','Mombasa','Dar es Salaam','Kampala','Lagos','Accra','Kigali'][randInt(0,7)];
  const dob = new Date(Date.now() - (randInt(18, 45) * 365 * 24 * 3600 * 1000)).toISOString();
  const about = ['Fun-loving and adventurous','Loves music and coffee','Enjoys hiking and reading','Foodie and traveler','Tech enthusiast and movie buff'][randInt(0,4)];
  const selectedHobbies = pickRandomSubset(hobbyOptions, 2, 4);
  const selectedInterests = pickRandomSubset(interestOptions, 2, 4);
  const lookingFor = pickRandomSubset(['male','female'], 1, 2);
  const minAge = randInt(18, 28);
  const maxAge = randInt(Math.min(minAge+2, 30), 60);
  const agePreference = { min: minAge, max: maxAge };
  const zone = pick(zones);
  const password = 'Password123!';

  return {
    gender, name, email, phone, country: country.name, city, dob, about,
    selectedHobbies, selectedInterests, lookingFor, agePreference, zone, password
  };
}

async function createOneUser(i) {
  const payload = buildPayload();
  console.log(`[${i}] Creating ${payload.name} <${payload.email}> (${payload.gender})`);

  const form = new FormData();
  form.append('phone', payload.phone);
  form.append('email', payload.email);
  form.append('code', '0000'); // placeholder
  form.append('emailCode', '0000');
  form.append('name', payload.name);
  form.append('dob', payload.dob);
  form.append('gender', payload.gender);
  form.append('nationality', payload.country);
  form.append('location', payload.city);
  form.append('about', payload.about);
  form.append('zone', payload.zone);
  form.append('hobbiesDesc', payload.selectedHobbies.join(', '));
  form.append('interestsDesc', payload.selectedInterests.join(', '));
  form.append('password', payload.password);

  form.append('lookingFor', JSON.stringify(payload.lookingFor));
  form.append('agePreference', JSON.stringify(payload.agePreference));
  form.append('selectedHobbies', JSON.stringify(payload.selectedHobbies));
  form.append('selectedInterests', JSON.stringify(payload.selectedInterests));

  // images
  const genderFolder = payload.gender === 'male' ? 'men' : 'women';
  for (let j = 0; j < 4; j++) {
    const idx = randInt(0, 99);
    const url = `https://randomuser.me/api/portraits/${genderFolder}/${idx}.jpg`;
    try {
      const { buffer, filename } = await downloadImage(url);
      form.append('gallery', buffer, { filename });
    } catch (err) {
      console.warn(`[${i}] image download failed (${url}): ${err && err.message ? err.message : err}. Appending placeholder.`);
      const placeholder = Buffer.from('R0lGODlhAQABAIAAAAAAAP///ywAAAAAAQABAAACAUwAOw==', 'base64'); // tiny gif
      form.append('gallery', placeholder, { filename: `placeholder-${j}.gif` });
    }
  }

  try {
    const url = `${API_URL}/api/auth/register`;
    const headers = form.getHeaders();
    const res = await axios.post(url, form, { headers, maxBodyLength: Infinity, timeout: 30000 });
    console.log(`[${i}] Created: status ${res.status}`);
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

(async () => {
  console.log(`Seeding ${COUNT} users to ${API_URL}/api/auth/register`);
  const results = [];
  for (let i = 1; i <= COUNT; i++) {
    // small jitter
    await new Promise((r) => setTimeout(r, randInt(200, 900)));
    // eslint-disable-next-line no-await-in-loop
    const result = await createOneUser(i);
    results.push(result);
  }
  const success = results.filter((r) => r.ok).length;
  const failed = results.length - success;
  console.log(`Seeding complete. Success: ${success}, Failed: ${failed}`);
  try {
    fs.writeFileSync(path.join(__dirname, 'seed-results-simple.json'), JSON.stringify({ timestamp: Date.now(), results }, null, 2));
  } catch (e) {}
})();
