const express = require('express');
const productController = require('../controllers/productController');
const { protect, restrictTo } = require('../middleware/auth');
const upload = require('../middleware/upload-dev'); // Use dev upload for now

const router = express.Router();

router.get('/', productController.getAllProducts);
router.get('/:id', productController.getProduct);

// Protected routes
router.use(protect);

// Vendor routes
router.get('/vendor/my-products', 
  restrictTo('vendor'), 
  productController.getVendorProducts
);

router.post('/', 
  restrictTo('vendor'), 
  upload.single('image'), // <-- ADD THIS MIDDLEWARE
  productController.createProduct
);

router.patch('/:id', 
  restrictTo('vendor'), 
  productController.updateProduct
);

router.delete('/:id', 
  restrictTo('vendor'), 
  productController.deleteProduct
);

module.exports = router;