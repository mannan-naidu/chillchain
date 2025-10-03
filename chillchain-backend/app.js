const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const mongoSanitize = require('express-mongo-sanitize');
const compression = require('compression');

// Import routes
const authRoutes = require('./routes/auth');
const productRoutes = require('./routes/products');
const orderRoutes = require('./routes/orders');
const facilityRoutes = require('./routes/facilities');
const temperatureRoutes = require('./routes/temperature');
const compartmentRoutes = require('./routes/compartments');

const globalErrorHandler = require('./middleware/errorHandler');

const app = express();

// Trust proxy
app.set('trust proxy', 1);

// Security middleware
app.use(helmet());

// ======== CORS CONFIGURATION UPDATED HERE ========
// This new configuration will allow requests from your Flutter web app
const corsOptions = {
  origin: (origin, callback) => {
    // The 'origin' is the URL of the frontend making the request.
    // We'll allow requests from any localhost port for development.
    // The '!origin' part allows for tools like Postman to work.
    if (!origin || /^http:\/\/localhost:\d+$/.test(origin)) {
      callback(null, true);
    } else {
      callback(new Error('Not allowed by CORS'));
    }
  },
  credentials: true,
};
app.use(cors(corsOptions));
// ===============================================

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
});
app.use('/api', limiter);

// Body parsing middleware
app.use(express.json({ limit: '10kb' }));
app.use(express.urlencoded({ extended: true, limit: '10kb' }));

// Data sanitization
//app.use(mongoSanitize());

// Compression
app.use(compression());

// Routes
app.use('/api/v1/auth', authRoutes);
app.use('/api/v1/products', productRoutes);
app.use('/api/v1/orders', orderRoutes);
app.use('/api/v1/facilities', facilityRoutes);
app.use('/api/v1/temperature', temperatureRoutes);
app.use('/api/v1/compartments', compartmentRoutes);

// Global error handler
app.use(globalErrorHandler);

// Handle unhandled routes
app.use((req, res, next) => {
  res.status(404).json({
    success: false,
    message: `Can't find ${req.originalUrl} on this server!`,
  });
});

module.exports = app;