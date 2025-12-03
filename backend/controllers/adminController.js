const User = require('../models/userModel');
const admin = require('../firebase');

exports.getPendingUsers = async (req, res) => {
  console.log("fetching pending users");
  try {
    const pendingUsers = await User.find({ approved: false });
    console.log(pendingUsers)
    res.status(200).json(pendingUsers);
  } catch (error) {
    console.error('Error fetching pending users:', error);
    res.status(500).json({ message: 'Server error fetching pending users' });
  }
};

exports.approveUser = async (req, res) => {
  const { userId } = req.body;
  if (!userId) {
    return res.status(400).json({ message: 'Missing userId' });
  }
  try {
    const user = await User.findByIdAndUpdate(
      userId,
      { approved: true },
      { new: true }
    );
    if (!user) return res.status(404).json({ message: 'User not found' });
    console.log(user);
    const message = {
	    notification: {
		    title: "Approved",
		    body: "Your've been approved as tramove transporter"
	    },
	    token: user.fcmToken,
     }
    await admin.messaging().send(message);
    res.status(200).json({ message: 'User approved', user });
  } catch (error) {
    console.error('Error approving user:', error);
    res.status(500).json({ message: 'Server error approving user' });
  }
};
