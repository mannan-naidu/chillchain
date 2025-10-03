const StorageFacility = require('../models/StorageFacility');
const Compartment = require('../models/Compartment');
const catchAsync = require('../utils/catchAsync');
const AppError = require('../utils/appError');

exports.getAllFacilities = catchAsync(async (req, res, next) => {
  const { page = 1, limit = 10, search, zone, latitude, longitude, maxDistance = 50 } = req.query;
  
  // Only show verified facilities to customers, show all to admins
  let query = { isActive: true };
  if (req.user && req.user.role !== 'admin') {
    query.isVerified = true;
  }
  
  if (search) {
    query.$or = [
      { name: { $regex: search, $options: 'i' } },
      { description: { $regex: search, $options: 'i' } }
    ];
  }

  let facilitiesQuery = StorageFacility.find(query)
    .populate('ownerId', 'name email phone');

  // Location-based search
  if (latitude && longitude) {
    facilitiesQuery = StorageFacility.find({
      ...query,
      'address.coordinates': {
        $near: {
          $geometry: {
            type: 'Point',
            coordinates: [longitude, latitude]
          },
          $maxDistance: maxDistance * 1000 // Convert km to meters
        }
      }
    }).populate('ownerId', 'name email phone');
  }

  const facilities = await facilitiesQuery
    .limit(limit * 1)
    .skip((page - 1) * limit)
    .sort({ rating: -1 });

  // Get compartments for each facility if zone filter is applied
  if (zone) {
    const facilitiesWithZone = [];
    for (const facility of facilities) {
      const compartments = await Compartment.find({
        facilityId: facility._id,
        temperatureZone: zone,
        status: 'available'
      });
      
      if (compartments.length > 0) {
        facility._doc.compartments = compartments;
        facilitiesWithZone.push(facility);
      }
    }
    return res.status(200).json({
      success: true,
      data: facilitiesWithZone
    });
  }

  res.status(200).json({
    success: true,
    data: facilities
  });
});

exports.getFacility = catchAsync(async (req, res, next) => {
  const facility = await StorageFacility.findById(req.params.id)
    .populate('ownerId', 'name email phone');

  if (!facility) {
    return next(new AppError('Facility not found', 404));
  }

  // Get compartments
  const compartments = await Compartment.find({ facilityId: facility._id });
  facility._doc.compartments = compartments;

  res.status(200).json({
    success: true,
    data: facility
  });
});

exports.createFacility = catchAsync(async (req, res, next) => {
  let facilityData;
  
  // Handle multipart form data (with image) or JSON data
  if (req.body.data) {
    // Multipart form data - parse the JSON string
    facilityData = JSON.parse(req.body.data);
  } else {
    // Regular JSON data
    facilityData = req.body;
  }
  
  // Add owner ID
  facilityData.ownerId = req.user._id;
  
  // Handle image upload if present
  if (req.file) {
    // In a real app, you'd upload to Cloudinary or similar
    // For now, we'll just store the filename
    facilityData.images = [req.file.filename];
  }
  
  const facility = await StorageFacility.create(facilityData);

  res.status(201).json({
    success: true,
    data: facility
  });
});

exports.getVendorFacilities = catchAsync(async (req, res, next) => {
  const facilities = await StorageFacility.find({ ownerId: req.user._id });
  
  // Get compartments for each facility
  for (const facility of facilities) {
    const compartments = await Compartment.find({ facilityId: facility._id });
    facility._doc.compartments = compartments;
  }

  res.status(200).json({
    success: true,
    data: facilities
  });
});

exports.updateFacility = catchAsync(async (req, res, next) => {
  const facility = await StorageFacility.findOne({
    _id: req.params.id,
    ownerId: req.user._id
  });

  if (!facility) {
    return next(new AppError('Facility not found or unauthorized', 404));
  }

  const updatedFacility = await StorageFacility.findByIdAndUpdate(
    req.params.id,
    req.body,
    { new: true, runValidators: true }
  );

  res.status(200).json({
    success: true,
    data: updatedFacility
  });
});

exports.deleteFacility = catchAsync(async (req, res, next) => {
  const facility = await StorageFacility.findOne({
    _id: req.params.id,
    ownerId: req.user._id
  });

  if (!facility) {
    return next(new AppError('Facility not found or unauthorized', 404));
  }

  await StorageFacility.findByIdAndUpdate(
    req.params.id,
    { isActive: false },
    { new: true }
  );

  res.status(200).json({
    success: true,
    message: 'Facility deleted successfully'
  });
});

exports.verifyFacility = catchAsync(async (req, res, next) => {
  const facility = await StorageFacility.findByIdAndUpdate(
    req.params.id,
    { isVerified: true },
    { new: true }
  );

  if (!facility) {
    return next(new AppError('Facility not found', 404));
  }

  res.status(200).json({
    success: true,
    data: facility
  });
});