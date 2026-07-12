const bcrypt = require("bcryptjs");
const User = require("../models/User");

exports.registerUser = async (req, res) => {
  try {
    const { name, email, password, role, licenseNumber, location, contact } = req.body;

    if (role === "Admin" || role === "Consumer") {
      return res.status(400).json({
        success: false,
        message: "This role cannot register from mobile app",
      });
    }

    if (!name || !email || !password || !role || !licenseNumber || !location || !contact) {
      return res.status(400).json({
        success: false,
        message: "All fields are required",
      });
    }

    const existingUser = await User.findOne({ email });

    if (existingUser) {
      return res.status(400).json({
        success: false,
        message: "User already registered",
      });
    }

    const passwordHash = await bcrypt.hash(password, 10);

    const user = await User.create({
      name,
      email,
      passwordHash,
      role,
      licenseNumber,
      location,
      contact,
      approvalStatus: "Pending",
    });

    res.status(201).json({
      success: true,
      message: "Registration submitted for admin approval",
      data: user,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.loginUser = async (req, res) => {
  try {
    const { email, password, role } = req.body;

    if (role === "Admin" && email === "admin@agrichain.com" && password === "admin123") {
      return res.json({
        success: true,
        message: "Admin login successful",
        data: { name: "Admin", email, role: "Admin", approvalStatus: "Approved" },
      });
    }

    const user = await User.findOne({ email, role });

    if (!user) {
      return res.status(401).json({
        success: false,
        message: "Invalid email, password, or role",
      });
    }

    const isMatch = await bcrypt.compare(password, user.passwordHash);

    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: "Invalid email, password, or role",
      });
    }

    if (user.approvalStatus !== "Approved") {
      return res.status(403).json({
        success: false,
        message: "Your account is pending admin approval",
      });
    }

    res.json({
      success: true,
      message: "Login successful",
      data: user,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.getPendingUsers = async (req, res) => {
  const pendingUsers = await User.find({ approvalStatus: "Pending" });

  res.json({
    success: true,
    data: pendingUsers,
  });
};

exports.getAllUsers = async (req, res) => {
  const users = await User.find();

  res.json({
    success: true,
    data: users,
  });
};

exports.approveUser = async (req, res) => {
  const user = await User.findById(req.params.id);

  if (!user) {
    return res.status(404).json({
      success: false,
      message: "User not found",
    });
  }

  user.approvalStatus = "Approved";
  await user.save();

  res.json({
    success: true,
    message: "User approved successfully",
    data: user,
  });
};

exports.rejectUser = async (req, res) => {
  const user = await User.findById(req.params.id);

  if (!user) {
    return res.status(404).json({
      success: false,
      message: "User not found",
    });
  }

  user.approvalStatus = "Rejected";
  await user.save();

  res.json({
    success: true,
    message: "User rejected successfully",
    data: user,
  });
};