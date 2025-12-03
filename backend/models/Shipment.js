const mongoose = require('mongoose');
const Schema = mongoose.Schema;

const ShipmentSchema = new Schema({
  from: {
    type: { lat: Number, lng: Number },
    required: true,
  },
  to: {
    type: { lat: Number, lng: Number },
    required: true,
  },
  mode: {
    type: String,
    enum: ['person', 'cargo'],
    required: true,
  },
  vehicle: {
    type: String,
    required: true,
  },
  status: {
    type: String,
    enum: ['Pending Assignment', 'Transporter Assigned', 'In Transit', 'Completed', 'Cancelled'],
    default: 'Pending Assignment',
  },
  createdBy: {
    type: Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  transporter: {
    type: Schema.Types.ObjectId,
    ref: 'User',
    default: null,
  },
  createdAt: {
    type: Date,
    default: Date.now,
  },
  transportCost: {
    type: Number,
  },
});

module.exports = mongoose.model('Shipment', ShipmentSchema);

