const Compartment = require('../models/Compartment');
const StorageFacility = require('../models/StorageFacility');
const catchAsync = require('../utils/catchAsync');
const AppError = require('../utils/appError');

exports.getFacilityCompartments = catchAsync(async (req, res, next) => {
  const { facilityId } = req.params;

  const compartments = await Compartment.find({ facilityId });

  res.status(200).json({
    success: true,
    data: compartments
  });
});

exports.getCompartment = catchAsync(async (req, res, next) => {
  const compartment = await Compartment.findById(req.params.id)
    .populate('facilityId', 'name ownerId');

  if (!compartment) {
    return next(new AppError('Compartment not found', 404));
  }

  res.status(200).json({
    success: true,
    data: compartment
  });
});

exports.createCompartment = catchAsync(async (req, res, next) => {
  const compartmentData = req.body;

  // Check if user owns the facility
  const facility = await StorageFacility.findById(compartmentData.facilityId);
  if (!facility || !facility.ownerId.equals(req.user._id)) {
    return next(new AppError('Unauthorized to add compartments to this facility', 403));
  }

  const compartment = await Compartment.create(compartmentData);

  res.status(201).json({
    success: true,
    data: compartment
  });
});

exports.updateCompartment = catchAsync(async (req, res, next) => {
  const compartment = await Compartment.findById(req.params.id)
    .populate('facilityId', 'ownerId');

  if (!compartment) {
    return next(new AppError('Compartment not found', 404));
  }

  // Check ownership
  if (!compartment.facilityId.ownerId.equals(req.user._id)) {
    return next(new AppError('Unauthorized', 403));
  }

  const updatedCompartment = await Compartment.findByIdAndUpdate(
    req.params.id,
    req.body,
    { new: true, runValidators: true }
  );

  res.status(200).json({
    success: true,
    data: updatedCompartment
  });
});

exports.deleteCompartment = catchAsync(async (req, res, next) => {
  const compartment = await Compartment.findById(req.params.id)
    .populate('facilityId', 'ownerId');

  if (!compartment) {
    return next(new AppError('Compartment not found', 404));
  }

  // Check ownership
  if (!compartment.facilityId.ownerId.equals(req.user._id)) {
    return next(new AppError('Unauthorized', 403));
  }

  await Compartment.findByIdAndDelete(req.params.id);

  res.status(204).json({
    success: true,
    data: null
  });
});

