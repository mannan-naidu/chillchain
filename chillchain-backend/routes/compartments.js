const express = require('express');
const compartmentController = require('../controllers/compartmentController');
const { protect, restrictTo } = require('../middleware/auth');

const router = express.Router();

router.use(protect);

// Get compartments for a facility
router.get('/facility/:facilityId', compartmentController.getFacilityCompartments);

// Vendor routes
router.post('/', 
  restrictTo('vendor'), 
  compartmentController.createCompartment
);

router.patch('/:id', 
  restrictTo('vendor'), 
  compartmentController.updateCompartment
);

router.delete('/:id', 
  restrictTo('vendor'), 
  compartmentController.deleteCompartment
);

// Get compartment details
router.get('/:id', compartmentController.getCompartment);

module.exports = router;