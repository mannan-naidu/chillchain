const Order = require('../models/Order');
const Product = require('../models/Product');
const catchAsync = require('../utils/catchAsync');
const AppError = require('../utils/appError');

exports.createOrder = catchAsync(async (req, res, next) => {
  const { items, deliveryAddress, notes } = req.body;
  
  // Validate products and calculate totals
  let subtotal = 0;
  const orderItems = [];

  for (const item of items) {
    const product = await Product.findById(item.productId);
    if (!product || !product.isActive) {
      return next(new AppError(`Product ${item.productId} not found`, 400));
    }
    
    if (product.stockQuantity < item.quantity) {
      return next(new AppError(`Insufficient stock for ${product.name}`, 400));
    }

    const itemTotal = product.price * item.quantity;
    subtotal += itemTotal;

    orderItems.push({
      productId: product._id,
      quantity: item.quantity,
      price: product.price,
      temperatureRequirement: product.temperatureRequirement
    });

    // Update stock
    product.stockQuantity -= item.quantity;
    await product.save();
  }

  // Calculate fees
  const deliveryFee = 4.99;
  const tax = subtotal * 0.1;
  const total = subtotal + deliveryFee + tax;

  const order = await Order.create({
    customerId: req.user._id,
    vendorId: orderItems[0].productId.vendorId || items[0].vendorId,
    items: orderItems,
    subtotal,
    tax,
    deliveryFee,
    total,
    deliveryAddress,
    customerNotes: notes
  });

  await order.populate('items.productId', 'name imageUrl');

  res.status(201).json({
    success: true,
    data: order
  });
});

exports.getOrders = catchAsync(async (req, res, next) => {
  const query = req.user.userType === 'vendor' 
    ? { vendorId: req.user._id }
    : { customerId: req.user._id };

  const orders = await Order.find(query)
    .populate('items.productId', 'name imageUrl')
    .populate('customerId', 'name email phone')
    .populate('vendorId', 'name email phone')
    .sort({ createdAt: -1 });

  res.status(200).json({
    success: true,
    data: orders
  });
});

exports.getOrder = catchAsync(async (req, res, next) => {
  const order = await Order.findById(req.params.id)
    .populate('items.productId', 'name imageUrl')
    .populate('customerId', 'name email phone')
    .populate('vendorId', 'name email phone');

  if (!order) {
    return next(new AppError('Order not found', 404));
  }

  // Check authorization
  const isAuthorized = order.customerId._id.equals(req.user._id) || 
                      order.vendorId._id.equals(req.user._id) ||
                      req.user.userType === 'admin';

  if (!isAuthorized) {
    return next(new AppError('Unauthorized access', 403));
  }

  res.status(200).json({
    success: true,
    data: order
  });
});

exports.updateOrderStatus = catchAsync(async (req, res, next) => {
  const { status } = req.body;
  const order = await Order.findById(req.params.id);

  if (!order) {
    return next(new AppError('Order not found', 404));
  }

  // Check authorization (vendor can update their orders)
  if (!order.vendorId.equals(req.user._id) && req.user.userType !== 'admin') {
    return next(new AppError('Unauthorized', 403));
  }

  order.status = status;
  order._updatedBy = req.user._id;
  await order.save();

  res.status(200).json({
    success: true,
    data: order
  });
});