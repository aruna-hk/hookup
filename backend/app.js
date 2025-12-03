const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const mongoose = require('mongoose');
dotenv.config();

const authRoutes = require('./routes/authRoutes');
const suitRoutes = require('./routes/suits.js');
const countries = require('./routes/countries.js');
const verifyRoutes = require('./routes/verification');
const app = express();

app.use(cors());
app.use(express.json());

app.use('/api/auth', authRoutes);
app.use('', verifyRoutes);
app.use('/api/auth', authRoutes);
app.use('/api/suits', suitRoutes);
app.use('/api/user', require('./routes/user'));
app.use('/api/countries', countries);

mongoose.connect("mongodb://127.0.0.1:27017/caspblove").then(() => console.log("Mongodb connected")).catch((error) => console.log(error));

module.exports = app;

