const Country = require('../models/Country');

exports.countries = async (req, res) => {
  console.log("__________getting countries________")
  try {
    const countries = await Country.find({}, {
      name: 1,
      code: 1,
      flag: 1,
      coordinates: 1,
      _id: 0
    }).sort({ name: 1 }); // sort by name (optional)
    res.json(countries);
  } catch (err) {
    res.status(500).json({ message: 'Error fetching countries', error: err.toString() });
  }
};
