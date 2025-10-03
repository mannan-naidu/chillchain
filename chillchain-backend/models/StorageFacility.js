const mongoose = require('mongoose');

const addressSchema = new mongoose.Schema({
  streetAddress: {
    type: String,
    required: [true, 'Street address is required']
  },
  city: {
    type: String,
    required: [true, 'City is required']
  },
  state: {
    type: String,
    required: [true, 'State is required']
  },
  postalCode: {
    type: String,
    required: [true, 'Postal code is required']
  },
  country: {
    type: String,
    default: 'USA'
  },
  coordinates: {
    latitude: {
      type: Number,
      required: [true, 'Latitude is required'],
      min: [-90, 'Invalid latitude'],
      max: [90, 'Invalid latitude']
    },
    longitude: {
      type: Number,
      required: [true, 'Longitude is required'],
      min: [-180, 'Invalid longitude'],
      max: [180, 'Invalid longitude']
    }
  }
});

const reviewSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  rating: {
    type: Number,
    required: [true, 'Rating is required'],
    min: [1, 'Rating must be at least 1'],
    max: [5, 'Rating cannot exceed 5']
  },
  comment: {
    type: String,
    maxlength: [500, 'Comment cannot exceed 500 characters']
  },
  createdAt: {
    type: Date,
    default: Date.now
  }
});

const facilitySchema = new mongoose.Schema({
  name: {
    type: String,
    required: [true, 'Facility name is required'],
    trim: true,
    maxlength: [200, 'Facility name cannot exceed 200 characters']
  },
  description: {
    type: String,
    maxlength: [1000, 'Description cannot exceed 1000 characters']
  },
  ownerId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'Owner ID is required']
  },
  address: {
    type: addressSchema,
    required: [true, 'Address is required']
  },
  contactPhone: {
    type: String,
    required: [true, 'Contact phone is required'],
    match: [/^\+?[\d\s\-\(\)]{10,}$/, 'Please enter a valid phone number']
  },
  licenseNumber: {
    type: String,
    required: [true, 'License number is required'],
    unique: true
  },
  isVerified: {
    type: Boolean,
    default: false
  },
  verificationDocuments: [String],
  images: [String],
  totalCapacity: {
    type: Number,
    required: [true, 'Total capacity is required'],
    min: [0, 'Capacity cannot be negative']
  },
  availableCapacity: {
    type: Number,
    required: [true, 'Available capacity is required'],
    min: [0, 'Available capacity cannot be negative']
  },
  hourlyRates: {
    frozen: { type: Number, min: 0 },
    chilled: { type: Number, min: 0 },
    cool: { type: Number, min: 0 },
    ambient: { type: Number, min: 0 }
  },
  dailyRates: {
    frozen: { type: Number, min: 0 },
    chilled: { type: Number, min: 0 },
    cool: { type: Number, min: 0 },
    ambient: { type: Number, min: 0 }
  },
  monthlyRates: {
    frozen: { type: Number, min: 0 },
    chilled: { type: Number, min: 0 },
    cool: { type: Number, min: 0 },
    ambient: { type: Number, min: 0 }
  },
  amenities: [{
    type: String,
    enum: ['loading_dock', 'packaging', 'sorting', '24x7_access', 'security', 'backup_power']
  }],
  operatingHours: {
    monday: { open: String, close: String },
    tuesday: { open: String, close: String },
    wednesday: { open: String, close: String },
    thursday: { open: String, close: String },
    friday: { open: String, close: String },
    saturday: { open: String, close: String },
    sunday: { open: String, close: String }
  },
  isActive: {
    type: Boolean,
    default: true
  },
  reviews: [reviewSchema],
  rating: {
    average: {
      type: Number,
      default: 0,
      min: [0, 'Rating cannot be less than 0'],
      max: [5, 'Rating cannot be more than 5']
    },
    count: {
      type: Number,
      default: 0,
      min: [0, 'Rating count cannot be negative']
    }
  }
}, {
  timestamps: true,
  toJSON: { virtuals: true },
  toObject: { virtuals: true }
});

// Indexes
facilitySchema.index({ 'address.coordinates': '2dsphere' });
facilitySchema.index({ ownerId: 1 });
facilitySchema.index({ isVerified: 1 });
facilitySchema.index({ isActive: 1 });

// Virtual for full address
addressSchema.virtual('fullAddress').get(function() {
  return `${this.streetAddress}, ${this.city}, ${this.state} ${this.postalCode}`;
});

// Update rating when reviews change
facilitySchema.methods.updateRating = function() {
  if (this.reviews.length === 0) {
    this.rating = { average: 0, count: 0 };
  } else {
    const sum = this.reviews.reduce((acc, review) => acc + review.rating, 0);
    this.rating = {
      average: Math.round((sum / this.reviews.length) * 10) / 10,
      count: this.reviews.length
    };
  }
};

module.exports = mongoose.model('StorageFacility', facilitySchema);