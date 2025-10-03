const express = require('express');
const multer = require('multer');
const facilityController = require('../controllers/facilityController');
const { protect, restrictTo } = require('../middleware/auth');

const router = express.Router();

// Configure multer for file uploads
const upload = multer({
  storage: multer.memoryStorage(), // Store in memory for now
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB limit
  },
  fileFilter: (req, file, cb) => {
    // Accept only image files
    if (file.mimetype.startsWith('image/')) {
      cb(null, true);
    } else {
      cb(new Error('Only image files are allowed'), false);
    }
  }
});

// Public routes
router.get('/', facilityController.getAllFacilities);
router.get('/:id', facilityController.getFacility);

// Protected routes
router.use(protect);

// Vendor routes
router.get('/vendor/my-facilities', 
  restrictTo('vendor'), 
  facilityController.getVendorFacilities
);

router.post('/', 
  restrictTo('vendor'),
  upload.single('image'), // Handle single image upload
  facilityController.createFacility
);

router.patch('/:id', 
  restrictTo('vendor'), 
  facilityController.updateFacility
);

router.delete('/:id', 
  restrictTo('vendor'), 
  facilityController.deleteFacility
);

// Admin routes
router.patch('/:id/verify', 
  restrictTo('admin'), 
  facilityController.verifyFacility
);

module.exports = router;