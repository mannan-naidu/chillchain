# ChillChain API Documentation

## Overview
This document lists all the REST APIs available in the ChillChain backend, including integrations with Google Maps, Mailtrap, and MongoDB Atlas.

## Base URL
- **Development**: `http://localhost:5000/api/v1`
- **Production**: `https://api.chillchain.com/v1`

## Authentication
All protected endpoints require a Bearer token in the Authorization header:
```
Authorization: Bearer <your-jwt-token>
```

---

## 🔐 Authentication APIs

### 1. User Registration
- **POST** `/auth/register`
- **Description**: Register a new user
- **Body**:
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "phoneNumber": "+1234567890",
  "userType": "customer" // customer, vendor, deliveryPartner, admin
}
```
- **Response**: User data + JWT token
- **Integrations**: MongoDB Atlas (user storage), Mailtrap (email verification)

### 2. User Login
- **POST** `/auth/login`
- **Description**: Authenticate user and get JWT token
- **Body**:
```json
{
  "email": "john@example.com",
  "password": "password123"
}
```
- **Response**: User data + JWT token
- **Integrations**: MongoDB Atlas (user verification)

### 3. Get User Profile
- **GET** `/auth/me`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Get current user's profile
- **Response**: User profile data
- **Integrations**: MongoDB Atlas (user data retrieval)

### 4. Forgot Password
- **POST** `/auth/forgot-password`
- **Description**: Send password reset email
- **Body**:
```json
{
  "email": "john@example.com"
}
```
- **Response**: Success message
- **Integrations**: Mailtrap (email sending)

### 5. Reset Password
- **PATCH** `/auth/reset-password/:token`
- **Description**: Reset password using token from email
- **Body**:
```json
{
  "password": "newpassword123"
}
```
- **Integrations**: MongoDB Atlas (password update)

### 6. Email Verification
- **GET** `/auth/verify-email/:token`
- **Description**: Verify email address using token
- **Integrations**: MongoDB Atlas (email verification status)

### 7. Logout
- **POST** `/auth/logout`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Logout user (invalidate token)
- **Integrations**: MongoDB Atlas (token blacklisting)

### 8. Update Password
- **PATCH** `/auth/update-password`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Update password for authenticated user
- **Body**:
```json
{
  "currentPassword": "oldpassword",
  "newPassword": "newpassword123"
}
```
- **Integrations**: MongoDB Atlas (password update)

---

## 🛍️ Product APIs

### 1. Get All Products
- **GET** `/products`
- **Query Parameters**:
  - `page` (optional): Page number (default: 1)
  - `limit` (optional): Items per page (default: 10)
  - `category` (optional): Filter by category
  - `search` (optional): Search in name/description
  - `zone` (optional): Filter by temperature zone
- **Description**: Get paginated list of products
- **Integrations**: MongoDB Atlas (product data retrieval)

### 2. Get Product by ID
- **GET** `/products/:id`
- **Description**: Get specific product details
- **Integrations**: MongoDB Atlas (product data retrieval)

### 3. Create Product
- **POST** `/products`
- **Headers**: `Authorization: Bearer <token>`
- **Content-Type**: `multipart/form-data`
- **Body** (form data):
  - `name`: Product name
  - `description`: Product description
  - `price`: Product price
  - `category`: Product category
  - `stockQuantity`: Stock quantity
  - `weight`: Product weight
  - `expiryDate`: Expiry date (ISO string)
  - `temperatureRequirement[minTemperature]`: Min temperature
  - `temperatureRequirement[maxTemperature]`: Max temperature
  - `temperatureRequirement[zone]`: Temperature zone
  - `image`: Product image file
- **Description**: Create new product (vendor only)
- **Integrations**: MongoDB Atlas (product storage), Cloudinary (image storage)

### 4. Update Product
- **PATCH** `/products/:id`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Update existing product (vendor only)
- **Integrations**: MongoDB Atlas (product update)

### 5. Delete Product
- **DELETE** `/products/:id`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Soft delete product (vendor only)
- **Integrations**: MongoDB Atlas (product soft delete)

### 6. Get Vendor Products
- **GET** `/products/vendor/my-products`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Get products created by current vendor
- **Integrations**: MongoDB Atlas (vendor product retrieval)

---

## 🏢 Facility APIs

### 1. Get All Facilities
- **GET** `/facilities`
- **Query Parameters**:
  - `page` (optional): Page number
  - `limit` (optional): Items per page
  - `latitude` (optional): User latitude for distance calculation
  - `longitude` (optional): User longitude for distance calculation
  - `search` (optional): Search in facility name/address
  - `zone` (optional): Filter by temperature zones
- **Description**: Get paginated list of storage facilities
- **Integrations**: MongoDB Atlas (facility data), Google Maps (distance calculation)

### 2. Get Facility by ID
- **GET** `/facilities/:id`
- **Description**: Get specific facility details
- **Integrations**: MongoDB Atlas (facility data retrieval)

### 3. Create Facility
- **POST** `/facilities`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Create new storage facility (vendor only)
- **Body**:
```json
{
  "name": "Central Storage Facility",
  "address": {
    "street": "123 Storage St",
    "city": "New York",
    "state": "NY",
    "postalCode": "10001",
    "country": "USA",
    "coordinates": {
      "latitude": 40.7128,
      "longitude": -74.0060
    }
  },
  "capacity": 1000,
  "temperatureZones": ["chilled", "frozen"],
  "isActive": true
}
```
- **Integrations**: MongoDB Atlas (facility storage), Google Maps (geocoding)

### 4. Update Facility
- **PATCH** `/facilities/:id`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Update existing facility (vendor only)
- **Integrations**: MongoDB Atlas (facility update)

### 5. Delete Facility
- **DELETE** `/facilities/:id`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Soft delete facility (vendor only)
- **Integrations**: MongoDB Atlas (facility soft delete)

### 6. Get Vendor Facilities
- **GET** `/facilities/vendor/my-facilities`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Get facilities owned by current vendor
- **Integrations**: MongoDB Atlas (vendor facility retrieval)

### 7. Verify Facility
- **PATCH** `/facilities/:id/verify`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Verify facility (admin only)
- **Integrations**: MongoDB Atlas (facility verification)

---

## 📦 Order APIs

### 1. Create Order
- **POST** `/orders`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Create new order (customer only)
- **Body**:
```json
{
  "items": [
    {
      "productId": "product_id_here",
      "quantity": 2,
      "price": 29.99
    }
  ],
  "deliveryAddress": {
    "street": "123 Delivery St",
    "city": "New York",
    "state": "NY",
    "postalCode": "10001",
    "country": "USA"
  },
  "deliveryDate": "2024-12-31T12:00:00.000Z",
  "specialInstructions": "Handle with care"
}
```
- **Integrations**: MongoDB Atlas (order storage), Mailtrap (order confirmation email)

### 2. Get Orders
- **GET** `/orders`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Get orders for current user
- **Integrations**: MongoDB Atlas (order retrieval)

### 3. Get Order by ID
- **GET** `/orders/:id`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Get specific order details
- **Integrations**: MongoDB Atlas (order data retrieval)

### 4. Update Order Status
- **PATCH** `/orders/:id/status`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Update order status (vendor/delivery partner only)
- **Body**:
```json
{
  "status": "confirmed" // pending, confirmed, preparing, in_transit, delivered, cancelled
}
```
- **Integrations**: MongoDB Atlas (order status update), Mailtrap (status update email)

---

## 🌡️ Temperature Monitoring APIs

### 1. Add Temperature Log
- **POST** `/temperature/logs`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Add temperature reading for facility/compartment
- **Body**:
```json
{
  "facilityId": "facility_id_here",
  "compartmentId": "compartment_id_here",
  "temperature": 2.5,
  "humidity": 65,
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```
- **Integrations**: MongoDB Atlas (temperature log storage)

### 2. Get Temperature Logs
- **GET** `/temperature/logs/:facilityId`
- **Headers**: `Authorization: Bearer <token>`
- **Query Parameters**:
  - `hours` (optional): Hours of data to retrieve (default: 24)
- **Description**: Get temperature logs for facility
- **Integrations**: MongoDB Atlas (temperature data retrieval)

### 3. Get Compartment Temperature Logs
- **GET** `/temperature/logs/:facilityId/:compartmentId`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Get temperature logs for specific compartment
- **Integrations**: MongoDB Atlas (compartment temperature data)

### 4. Get Active Alerts
- **GET** `/temperature/alerts/:facilityId`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Get active temperature alerts for facility
- **Integrations**: MongoDB Atlas (alert data retrieval)

### 5. Acknowledge Alert
- **PATCH** `/temperature/alerts/:alertId/acknowledge`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Acknowledge temperature alert
- **Integrations**: MongoDB Atlas (alert acknowledgment)

---

## 🏗️ Compartment APIs

### 1. Get Facility Compartments
- **GET** `/compartments/facility/:facilityId`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Get all compartments for a facility
- **Integrations**: MongoDB Atlas (compartment data retrieval)

### 2. Create Compartment
- **POST** `/compartments`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Create new compartment
- **Body**:
```json
{
  "facilityId": "facility_id_here",
  "name": "Chilled Storage A",
  "temperatureZone": "chilled",
  "capacity": 100,
  "isActive": true
}
```
- **Integrations**: MongoDB Atlas (compartment storage)

### 3. Update Compartment
- **PATCH** `/compartments/:id`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Update existing compartment
- **Integrations**: MongoDB Atlas (compartment update)

### 4. Delete Compartment
- **DELETE** `/compartments/:id`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Soft delete compartment
- **Integrations**: MongoDB Atlas (compartment soft delete)

### 5. Get Compartment by ID
- **GET** `/compartments/:id`
- **Headers**: `Authorization: Bearer <token>`
- **Description**: Get specific compartment details
- **Integrations**: MongoDB Atlas (compartment data retrieval)

---

## 🔗 External Integrations

### Google Maps Integration
- **Purpose**: Location services, distance calculations, geocoding
- **Used in**: Facility APIs (address geocoding, distance calculations)
- **Configuration**: Google Maps API key required in backend environment

### Mailtrap Integration
- **Purpose**: Email sending for notifications and verification
- **Used in**: 
  - User registration (email verification)
  - Password reset (reset link emails)
  - Order notifications (confirmation, status updates)
- **Configuration**: Mailtrap SMTP credentials required in backend environment

### MongoDB Atlas Integration
- **Purpose**: Primary database for all application data
- **Collections**:
  - `users`: User accounts and profiles
  - `products`: Product catalog
  - `facilities`: Storage facilities
  - `compartments`: Storage compartments
  - `orders`: Customer orders
  - `temperatureLogs`: Temperature monitoring data
  - `alerts`: Temperature alerts
- **Configuration**: MongoDB Atlas connection string required

### Cloudinary Integration
- **Purpose**: Image storage and management
- **Used in**: Product image uploads
- **Configuration**: Cloudinary credentials required in backend environment

---

## 🧪 Testing

### Postman Collection
- Import `chillchain-api-tests.postman_collection.json` into Postman
- Set base URL variable to your backend URL
- Run collection to test all endpoints

### Selenium Test Suite
- Run `python selenium_tests.py` to test web application functionality
- Requires Chrome browser and ChromeDriver
- Tests UI interactions, API connectivity, and integrations

### Manual Testing Checklist
- [ ] User registration and login
- [ ] Product CRUD operations
- [ ] Facility management
- [ ] Order creation and tracking
- [ ] Temperature monitoring
- [ ] Email notifications
- [ ] Google Maps integration
- [ ] Image upload functionality

---

## 📝 Notes

1. **CORS**: Backend is configured to allow requests from localhost for development
2. **Rate Limiting**: 100 requests per 15 minutes per IP
3. **File Upload**: Product images are uploaded to Cloudinary
4. **Error Handling**: All endpoints return consistent error format
5. **Validation**: Input validation is performed on all endpoints
6. **Security**: JWT tokens for authentication, password hashing, data sanitization
