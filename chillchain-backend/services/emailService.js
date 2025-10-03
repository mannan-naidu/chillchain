const nodemailer = require('nodemailer');

const createTransporter = () => {
  if (process.env.NODE_ENV === 'production') {
    return nodemailer.createTransporter({
      service: 'SendGrid', // or your preferred service
      auth: {
        user: process.env.SENDGRID_USERNAME,
        pass: process.env.SENDGRID_PASSWORD
      }
    });
  } else {
    return nodemailer.createTransporter({
      host: process.env.EMAIL_HOST || 'smtp.mailtrap.io',
      port: process.env.EMAIL_PORT || 2525,
      auth: {
        user: process.env.EMAIL_USERNAME || 'test',
        pass: process.env.EMAIL_PASSWORD || 'test'
      }
    });
  }
};

const sendEmail = async (options) => {
  try {
    const transporter = createTransporter();

    const mailOptions = {
      from: `ChillChain <${process.env.EMAIL_FROM || 'noreply@chillchain.com'}>`,
      to: options.email,
      subject: options.subject,
      text: options.message,
      html: options.html
    };

    await transporter.sendMail(mailOptions);
    console.log('✅ Email sent successfully:', options.subject);
  } catch (error) {
    console.log('⚠️ Email service error (ignored for development):', error.message);
    // Don't throw error in development - just log it
  }
};

module.exports = sendEmail;