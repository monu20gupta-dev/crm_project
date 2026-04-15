const pool = require('../../db/pool');

const createTask = async ({
  enquiry_id,
  title,
  due_date,
  priority,
  status,
}) => {
  const query = `
    INSERT INTO tasks (
      enquiry_id,
      title,
      due_date,
      priority,
      status
    )
    VALUES ($1, $2, $3, $4, $5)
    RETURNING *;
  `;

  const values = [
    enquiry_id,
    title,
    due_date,
    priority || 'medium',
    status || 'pending',
  ];

  const result = await pool.query(query, values);
  return result.rows[0];
};

const getTasksByEnquiryId = async (enquiryId) => {
  const query = `
    SELECT *
    FROM tasks
    WHERE enquiry_id = $1
    ORDER BY id DESC;
  `;

  const result = await pool.query(query, [enquiryId]);
  return result.rows;
};

const updateTaskStatus = async (id, status) => {
  const query = `
    UPDATE tasks
    SET status = $1
    WHERE id = $2
    RETURNING *;
  `;

  const result = await pool.query(query, [status, id]);
  return result.rows[0];
};

const createAutoTask = async ({
  enquiry_id,
  title,
  due_date,
  priority,
}) => {
  const query = `
    INSERT INTO tasks (
      enquiry_id,
      title,
      due_date,
      priority,
      status
    )
    VALUES ($1, $2, $3, $4, 'pending')
    RETURNING *;
  `;

  const values = [
    enquiry_id,
    title,
    due_date,
    priority || 'medium',
  ];

  const result = await pool.query(query, values);
  return result.rows[0];
};

module.exports = {
  createTask,
  getTasksByEnquiryId,
  updateTaskStatus,
  createAutoTask,
};