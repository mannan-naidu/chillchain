const mongoose = require('mongoose');

const temperatureRequirementSchema = new mongoose.Schema({
  minTemperature: {
    type: Number,
    required: [true, 'Minimum temperature is required']
  },
  maxTemperature: {
    type: Number,
    required: [true, 'Maximum temperature is required'],
    validate: {
      validator: function(val) {
        return val > this.minTemperature;
      },
      message: 'Maximum temperature must be greater than minimum temperature'
    }
  },
  zone: {
    type: String,
    required: [true, 'Temperature zone is required'],
    enum: {
      values: ['frozen', 'chilled', 'cool', 'ambient'],
      message: 'Invalid temperature zone'
    }
  }
});

const productSchema = new mongoose.Schema({
  name: {
    type: String,
    required: [true, 'Product name is required'],
    trim: true,
    maxlength: [200, 'Product name cannot exceed 200 characters']
  },
  description: {
    type: String,
    required: [true, 'Product description is required'],
    maxlength: [1000, 'Description cannot exceed 1000 characters']
  },
  price: {
    type: Number,
    required: [true, 'Price is required'],
    min: [0, 'Price cannot be negative']
  },
  category: {
    type: String,
    required: [true, 'Category is required'],
    enum: {
      values: ['Dairy', 'Meat', 'Seafood', 'Fruits', 'Vegetables', 'Frozen Foods', 'Bakery', 'Beverages'],
      message: 'Invalid category'
    }
  },
  temperatureRequirement: {
    type: temperatureRequirementSchema,
    required: [true, 'Temperature requirement is required']
  },
  stockQuantity: {
    type: Number,
    required: [true, 'Stock quantity is required'],
    min: [0, 'Stock quantity cannot be negative'],
    validate: {
      validator: Number.isInteger,
      message: 'Stock quantity must be an integer'
    }
  },
  weight: {
    type: Number,
    required: [true, 'Weight is required'],
    min: [0, 'Weight cannot be negative']
  },
  expiryDate: {
    type: Date,
    required: [true, 'Expiry date is required'],
    validate: {
      validator: function(val) {
        return val > new Date();
      },
      message: 'Expiry date must be in the future'
    }
  },
  imageUrl: String,
  images: [String],
  vendorId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'Vendor ID is required']
  },
  isActive: {
    type: Boolean,
    default: true
  },
  tags: [String],
  nutritionInfo: {
    calories: Number,
    protein: Number,
    carbs: Number,
    fat: Number,
    fiber: Number
  },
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
productSchema.index({ name: 'text', description: 'text' });
productSchema.index({ category: 1 });
productSchema.index({ vendorId: 1 });
productSchema.index({ 'temperatureRequirement.zone': 1 });
productSchema.index({ price: 1 });
productSchema.index({ createdAt: -1 });

// Virtual for checking if product is low stock
productSchema.virtual('isLowStock').get(function() {
  return this.stockQuantity < 10;
});

// Virtual for checking if product is expired
productSchema.virtual('isExpired').get(function() {
  return this.expiryDate < new Date();
});

module.exports = mongoose.model('Product', productSchema);