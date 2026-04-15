const pool = require('../../db/pool');

const createEnquiry = async ({
  student_name,
  phone,
  email,
  source_id,
  course_id,
  status,
  lead_temperature,
  assigned_to,
}) => {
  const query = `
    INSERT INTO enquiries (
      student_name,
      phone,
      email,
      source_id,
      course_id,
      status,
      lead_temperature,
      assigned_to
    )
    VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
    RETURNING *;
  `;

  const values = [
    student_name,
    phone,
    email,
    source_id || null,
    course_id || null,
    status || 'new',
    lead_temperature || 'cold',
    assigned_to || null,
  ];

  console.log('INSERT VALUES:', values);

  const result = await pool.query(query, values);
  console.log('INSERT RESULT:', result.rows[0]);

  return result.rows[0];
};

const getAllEnquiries = async ({ role, user_id, branch_id }) => {
  let query = `
    SELECT
      e.*,
      s.name AS source_name,
      c.name AS course_name,
      u.name AS assigned_user_name
    FROM enquiries e
    LEFT JOIN sources s ON e.source_id = s.id
    LEFT JOIN courses c ON e.course_id = c.id
    LEFT JOIN users u ON e.assigned_to = u.id
  `;

  const values = [];

  if (role === 'counsellor') {
    query += ` WHERE e.assigned_to = $1`;
    values.push(user_id);
  } else if (role === 'branch_manager') {
  query += `
    WHERE (
      e.assigned_to IN (
        SELECT id FROM users WHERE branch_id = $1
      )
      OR e.assigned_to IS NULL
    )
  `;
  values.push(branch_id);
}

  query += ` ORDER BY e.id DESC`;

  const result = await pool.query(query, values);
  return result.rows;
};

const getEnquiryById = async (id) => {
  const query = `
    SELECT
      e.*,
      s.name AS source_name,
      c.name AS course_name,
      u.name AS assigned_user_name
    FROM enquiries e
    LEFT JOIN sources s ON e.source_id = s.id
    LEFT JOIN courses c ON e.course_id = c.id
    LEFT JOIN users u ON e.assigned_to = u.id
    WHERE e.id = $1;
  `;

  const result = await pool.query(query, [id]);
  return result.rows[0];
};

const updateEnquiryStatus = async (id, status) => {
  const query = `
    UPDATE enquiries
    SET status = $1
    WHERE id = $2
    RETURNING id;
  `;

  await pool.query(query, [status, id]);
  return getEnquiryById(id);
};

const assignEnquiry = async (enquiryId, assignedTo) => {
  const query = `
    UPDATE enquiries
    SET assigned_to = $1
    WHERE id = $2
    RETURNING id;
  `;

  await pool.query(query, [assignedTo, enquiryId]);
  return getEnquiryById(enquiryId);
};

const getEnquiryBasicById = async (id) => {
  const query = `
    SELECT e.*, u.branch_id AS assigned_user_branch_id
    FROM enquiries e
    LEFT JOIN users u ON e.assigned_to = u.id
    WHERE e.id = $1;
  `;

  const result = await pool.query(query, [id]);
  return result.rows[0];
};

const updateLeadTemperature = async (id, leadTemperature) => {
  const query = `
    UPDATE enquiries
    SET lead_temperature = $1
    WHERE id = $2
    RETURNING id;
  `;

  await pool.query(query, [leadTemperature, id]);
  return getEnquiryById(id);
};

const updateOutcome = async (id, outcome) => {
  const query = `
    UPDATE enquiries
    SET outcome = $1
    WHERE id = $2
    RETURNING id;
  `;

  await pool.query(query, [outcome, id]);
  return getEnquiryById(id);
};

module.exports = {
  createEnquiry,
  getAllEnquiries,
  getEnquiryById,
  getEnquiryBasicById,
  updateEnquiryStatus,
  assignEnquiry,
  updateLeadTemperature,
  updateOutcome,
};