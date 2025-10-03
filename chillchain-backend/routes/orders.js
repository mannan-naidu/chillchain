const express = require('express');
const orderController = require('../controllers/orderController');
const { protect, restrictTo } = require('../middleware/auth');

const router = express.Router();

router.use(protect);

router.post('/', restrictTo('customer'), orderController.createOrder);
router.get('/', orderController.getOrders);
router.get('/:id', orderController.getOrder);

// Vendor routes
router.patch('/:id/status', 
  restrictTo('vendor', 'admin'), 
  orderController.updateOrderStatus
);

module.exports = router;