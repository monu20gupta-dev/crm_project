const pool = require('../../db/pool');

const getAllCourses = async () => {
  const query = `
    SELECT *
    FROM courses
    ORDER BY id ASC;
  `;

  const result = await pool.query(query);
  return result.rows;
};

module.exports = {
  getAllCourses,
};