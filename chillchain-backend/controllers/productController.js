const Product = require('../models/Product');
const catchAsync = require('../utils/catchAsync');
const AppError = require('../utils/appError');

exports.getAllProducts = catchAsync(async (req, res, next) => {
  const { page = 1, limit = 10, category, search, zone } = req.query;
  
  const query = { isActive: true };
  
  if (category) query.category = category;
  if (search) {
    query.$or = [
      { name: { $regex: search, $options: 'i' } },
      { description: { $regex: search, $options: 'i' } }
    ];
  }
  if (zone) query['temperatureRequirement.zone'] = zone;

  const products = await Product.find(query)
    .populate('vendorId', 'name email phone')
    .limit(limit * 1)
    .skip((page - 1) * limit)
    .sort({ createdAt: -1 });

  const total = await Product.countDocuments(query);

  res.status(200).json({
    success: true,
    data: products,
    pagination: {
      currentPage: page,
      totalPages: Math.ceil(total / limit),
      totalItems: total
    }
  });
});

exports.getProduct = catchAsync(async (req, res, next) => {
  const product = await Product.findById(req.params.id)
    .populate('vendorId', 'name email phone');

  if (!product) {
    return next(new AppError('Product not found', 404));
  }

  res.status(200).json({
    success: true,
    data: product
  });
});

exports.createProduct = catchAsync(async (req, res, next) => {
  let productData;
  
  // Handle multipart form data (with image) or JSON data
  if (req.body.data) {
    // Multipart form data - parse the JSON string
    productData = JSON.parse(req.body.data);
  } else {
    // Regular JSON data
    productData = req.body;
  }
  
  // Add vendor ID
  productData.vendorId = req.user._id;

  // If an image was uploaded, add its URL to the product data
  if (req.file) {
    // For development, just store a placeholder URL
    productData.imageUrl = `https://via.placeholder.com/300x200?text=${productData.name || 'Product'}`;
  }

  const product = await Product.create(productData);

  res.status(201).json({
    success: true,
    data: product
  });
});

exports.updateProduct = catchAsync(async (req, res, next) => {
  const product = await Product.findOneAndUpdate(
    { _id: req.params.id, vendorId: req.user._id },
    req.body,
    { new: true, runValidators: true }
  );

  if (!product) {
    return next(new AppError('Product not found or unauthorized', 404));
  }

  res.status(200).json({
    success: true,
    data: product
  });
});

exports.deleteProduct = catchAsync(async (req, res, next) => {
  const product = await Product.findOneAndUpdate(
    { _id: req.params.id, vendorId: req.user._id },
    { isActive: false },
    { new: true }
  );

  if (!product) {
    return next(new AppError('Product not found or unauthorized', 404));
  }

  res.status(200).json({
    success: true,
    message: 'Product deleted successfully'
  });
});

exports.getVendorProducts = catchAsync(async (req, res, next) => {
  const products = await Product.find({ 
    vendorId: req.user._id,
    isActive: true 
  }).sort({ createdAt: -1 });

  res.status(200).json({
    success: true,
    data: products
  });
});