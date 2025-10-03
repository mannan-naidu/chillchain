const mongoose = require('mongoose');

const temperatureLogSchema = new mongoose.Schema({
  facilityId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'StorageFacility',
    required: true
  },
  compartmentId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Compartment',
    required: true
  },
  temperature: {
    type: Number,
    required: true
  },
  zone: {
    type: String,
    enum: ['frozen', 'chilled', 'cool', 'ambient'],
    required: true
  },
  deviceId: String,
  isWithinRange: {
    type: Boolean,
    default: true
  },
  alertSent: {
    type: Boolean,
    default: false
  }
}, { timestamps: true });

module.exports = mongoose.model('TemperatureLog', temperatureLogSchema);