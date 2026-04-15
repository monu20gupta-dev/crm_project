const pool = require('../../db/pool');

const createUser = async ({ name, email, password, role, branch_id }) => {
  const query = `
    INSERT INTO users (name, email, password, role, branch_id)
    VALUES ($1, $2, $3, $4, $5)
    RETURNING id, name, email, role, branch_id, created_at;
  `;

  const values = [name, email, password, role || 'staff', branch_id || null];
  const result = await pool.query(query, values);
  return result.rows[0];
};

const getUserByEmail = async (email) => {
  const query = `
    SELECT u.*, b.name AS branch_name
    FROM users u
    LEFT JOIN branches b ON u.branch_id = b.id
    WHERE u.email = $1;
  `;

  const result = await pool.query(query, [email]);
  return result.rows[0];
};

const getAllUsers = async () => {
  const query = `
    SELECT id, name, role, branch_id
    FROM users
    ORDER BY id ASC;
  `;
  const result = await pool.query(query);
  return result.rows;
};

module.exports = {
  createUser,
  getUserByEmail,
  getAllUsers,
};