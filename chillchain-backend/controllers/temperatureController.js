const TemperatureLog = require('../models/TemperatureLog');
const Compartment = require('../models/Compartment');
const catchAsync = require('../utils/catchAsync');
const AppError = require('../utils/appError');

exports.getTemperatureLogs = catchAsync(async (req, res, next) => {
  const { facilityId } = req.params;
  const { page = 1, limit = 50, hours = 24 } = req.query;

  const startTime = new Date(Date.now() - hours * 60 * 60 * 1000);

  const logs = await TemperatureLog.find({
    facilityId,
    createdAt: { $gte: startTime }
  })
    .populate('compartmentId', 'name temperatureZone')
    .limit(limit * 1)
    .skip((page - 1) * limit)
    .sort({ createdAt: -1 });

  res.status(200).json({
    success: true,
    data: logs
  });
});

exports.addTemperatureLog = catchAsync(async (req, res, next) => {
  const { facilityId, compartmentId, temperature, deviceId } = req.body;

  // Get compartment to check temperature thresholds
  const compartment = await Compartment.findById(compartmentId);
  if (!compartment) {
    return next(new AppError('Compartment not found', 404));
  }

  const isWithinRange = temperature >= compartment.minTemperature && 
                        temperature <= compartment.maxTemperature;

  const temperatureLog = await TemperatureLog.create({
    facilityId,
    compartmentId,
    temperature,
    zone: compartment.temperatureZone,
    deviceId,
    isWithinRange
  });

  // Update compartment current temperature
  compartment.currentTemperature = temperature;
  await compartment.save();

  res.status(201).json({
    success: true,
    data: temperatureLog
  });
});

exports.getActiveAlerts = catchAsync(async (req, res, next) => {
  const { facilityId } = req.params;

  const alerts = await TemperatureLog.find({
    facilityId,
    isWithinRange: false,
    alertSent: false,
    createdAt: { $gte: new Date(Date.now() - 24 * 60 * 60 * 1000) }
  })
    .populate('compartmentId', 'name temperatureZone minTemperature maxTemperature')
    .sort({ createdAt: -1 });

  res.status(200).json({
    success: true,
    data: alerts
  });
});

exports.acknowledgeAlert = catchAsync(async (req, res, next) => {
  const { alertId } = req.params;

  const alert = await TemperatureLog.findByIdAndUpdate(
    alertId,
    { alertSent: true },
    { new: true }
  );

  if (!alert) {
    return next(new AppError('Alert not found', 404));
  }

  res.status(200).json({
    success: true,
    data: alert
  });
});

exports.getCompartmentLogs = catchAsync(async (req, res, next) => {
  const { facilityId, compartmentId } = req.params;
  const { hours = 24 } = req.query;

  const startTime = new Date(Date.now() - hours * 60 * 60 * 1000);

  const logs = await TemperatureLog.find({
    facilityId,
    compartmentId,
    createdAt: { $gte: startTime }
  }).sort({ createdAt: -1 });

  res.status(200).json({
    success: true,
    data: logs
  });
});