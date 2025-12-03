const express = require('express');
const router = express.Router();
const locationController = require('../controllers/locationController');

// get route from A to B /api/route
router.post('', locationController.updateLocation);

module.exports = router;
