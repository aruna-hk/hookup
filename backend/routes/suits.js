const express = require('express');
const router = express.Router();
const controller = require('../controllers/suitsController');
const auth = require('../middleware/authMiddleware');

router.get('', auth, controller.getSuits);

module.exports = router;
