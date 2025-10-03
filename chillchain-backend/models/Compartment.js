const mongoose = require('mongoose');

const compartmentSchema = new mongoose.Schema({
  name: {
    type: String,
    required: [true, 'Compartment name is required']
  },
  facilityId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'StorageFacility',
    required: true
  },
  temperatureZone: {
    type: String,
    enum: ['frozen', 'chilled', 'cool', 'ambient'],
    required: true
  },
  capacity: {
    type: Number,
    required: true,
    min: 0
  },
  currentCapacity: {
    type: Number,
    default: 0,
    min: 0
  },
  minTemperature: Number,
  maxTemperature: Number,
  currentTemperature: Number,
  status: {
    type: String,
    enum: ['available', 'occupied', 'maintenance', 'reserved'],
    default: 'available'
  },
  currentOrderId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Order'
  }
}, { timestamps: true });

compartmentSchema.virtual('availableCapacity').get(function() {
  return this.capacity - this.currentCapacity;
});

module.exports = mongoose.model('Compartment', compartmentSchema);