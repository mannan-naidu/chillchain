const multer = require('multer');

// Simple multer configuration for development
const storage = multer.memoryStorage();

const upload = multer({
  storage: storage,
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB limit
  },
  fileFilter: (req, file, cb) => {
    // Accept all file types for development testing
    // In production, you should restrict to image files only
    cb(null, true);
  }
});

module.exports = upload;
