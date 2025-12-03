const nodemailer = require('nodemailer');

const createEmailTransporter = () => {
  return nodemailer.createTransport({
    service: 'gmail',
    auth: {
      user: 'kiptooharon.hk@gmail.com', // suppose to be company mail address
      pass: 'sfwuaykgvibbguvh', //Your Gmail app password
    },
  });
};


exports.transporter = createEmailTransporter();
