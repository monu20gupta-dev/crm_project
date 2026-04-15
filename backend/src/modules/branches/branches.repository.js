const pool = require('../../db/pool');

const getAllBranches = async () => {
  const query = `
    SELECT *
    FROM branches
    ORDER BY id ASC;
  `;

  const result = await pool.query(query);
  return result.rows;
};

module.exports = {
  getAllBranches,
};