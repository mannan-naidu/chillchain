// Quick fix for email service - disable email verification for development
const nodemailer = require('nodemailer');

const createTransporter = () => {
  // For development, use a mock transporter that doesn't actually send emails
  return {
    sendMail: async (options) => {
      console.log('📧 MOCK EMAIL SENT:', {
        to: options.to,
        subject: options.subject,
        message: options.text
      });
      return Promise.resolve();
    }
  };
};

const sendEmail = async (options) => {
  try {
    const transporter = createTransporter();
    await transporter.sendMail({
      from: 'ChillChain <noreply@chillchain.com>',
      to: options.email,
      subject: options.subject,
      text: options.message,
      html: options.html
    });
    console.log('✅ Email sent successfully (mock)');
  } catch (error) {
    console.log('⚠️ Email service error (ignored for development):', error.message);
    // Don't throw error in development
  }
};

module.exports = sendEmail;
