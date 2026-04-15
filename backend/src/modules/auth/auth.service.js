const bcrypt = require('bcryptjs');
const authRepository = require('./auth.repository');

const registerUser = async ({ name, email, password, role, branch_id }) => {
  if (!name || !email || !password) {
    throw new Error('name, email and password are required');
  }

  const existingUser = await authRepository.getUserByEmail(email);

  if (existingUser) {
    throw new Error('User already exists with this email');
  }

  const hashedPassword = await bcrypt.hash(password, 10);

  return authRepository.createUser({
    name,
    email,
    password: hashedPassword,
    role,
    branch_id,
  });
};

const getAllUsers = async () => {
  return authRepository.getAllUsers();
};

const loginUser = async ({ email, password }) => {
  if (!email || !password) {
    throw new Error('email and password are required');
  }

  const user = await authRepository.getUserByEmail(email);

  if (!user) {
    throw new Error('Invalid email or password');
  }

  const isPasswordValid = await bcrypt.compare(password, user.password);

  if (!isPasswordValid) {
    throw new Error('Invalid email or password');
  }

  return {
    id: user.id,
    name: user.name,
    email: user.email,
    role: user.role,
    branch_id: user.branch_id,
    branch_name: user.branch_name,
  };
};

module.exports = {
  registerUser,
  loginUser,
  getAllUsers,
};