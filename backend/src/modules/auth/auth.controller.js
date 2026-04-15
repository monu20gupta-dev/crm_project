const authService = require('./auth.service');

const registerUser = async (req, res) => {
  try {
    const user = await authService.registerUser(req.body);

    res.status(201).json({
      message: 'User registered successfully',
      data: user,
    });
  } catch (error) {
    res.status(400).json({
      message: error.message || 'Registration failed',
    });
  }
};

const loginUser = async (req, res) => {
  try {
    const user = await authService.loginUser(req.body);

    res.status(200).json({
      message: 'Login successful',
      data: user,
    });
  } catch (error) {
    res.status(400).json({
      message: error.message || 'Login failed',
    });
  }
};

const getAllUsers = async (req, res) => {
  try {
    const users = await authService.getAllUsers();

    res.status(200).json({
      message: 'Users fetched successfully',
      data: users,
    });
  } catch (error) {
    res.status(500).json({
      message: error.message || 'Failed to fetch users',
    });
  }
};

module.exports = {
  registerUser,
  loginUser,
  getAllUsers,
};