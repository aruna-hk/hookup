const express = require('express');
const router = express.Router();
const shipmentController = require('../controllers/shipmentController');

// POST /api/shipments - Create shipment
router.post('/', shipmentController.createShipment);

// GET /api/shipments - Get all shipments (for frontend to refresh list)
router.get('/', shipmentController.getShipments);

//assign transporter
router.post('/assignment/', shipmentController.assignTransporter);

module.exports = router;
