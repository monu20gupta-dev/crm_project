const pool = require('../../db/pool');

const getAllSources = async () => {
  const query = `
    SELECT *
    FROM sources
    ORDER BY id ASC;
  `;

  const result = await pool.query(query);
  return result.rows;
};

module.exports = {
  getAllSources,
};