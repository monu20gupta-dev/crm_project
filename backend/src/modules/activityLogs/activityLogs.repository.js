const pool = require('../../db/pool');

const createActivityLog = async ({
  enquiry_id,
  outcome,
  note,
  created_by,
}) => {
  const query = `
    INSERT INTO activity_logs (
      enquiry_id,
      action,
      outcome,
      note,
      created_by
    )
    VALUES ($1, $2, $3, $4, $5)
    RETURNING *;
  `;

  const values = [
    enquiry_id,
    `Status updated to ${outcome}`,
    outcome,
    note || null,
    created_by || null,
  ];

  const result = await pool.query(query, values);
  return result.rows[0];
};

const getActivityLogsByEnquiryId = async (enquiryId) => {
  const query = `
    SELECT *
    FROM activity_logs
    WHERE enquiry_id = $1
    ORDER BY id DESC;
  `;

  const result = await pool.query(query, [enquiryId]);
  return result.rows;
};

module.exports = {
  createActivityLog,
  getActivityLogsByEnquiryId,
};