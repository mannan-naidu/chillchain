const express = require('express');
const temperatureController = require('../controllers/temperatureController');
const { protect, restrictTo } = require('../middleware/auth');

const router = express.Router();

router.use(protect);

// Get temperature logs
router.get('/logs/:facilityId', temperatureController.getTemperatureLogs);
router.get('/logs/:facilityId/:compartmentId', temperatureController.getCompartmentLogs);

// Add temperature reading (for IoT devices or manual entry)
router.post('/logs', 
  restrictTo('vendor', 'admin'), 
  temperatureController.addTemperatureLog
);

// Get alerts
router.get('/alerts/:facilityId', 
  restrictTo('vendor', 'admin'), 
  temperatureController.getActiveAlerts
);

// Acknowledge alert
router.patch('/alerts/:alertId/acknowledge', 
  restrictTo('vendor', 'admin'), 
  temperatureController.acknowledgeAlert
);

module.exports = router;