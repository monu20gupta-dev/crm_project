const pool = require('../../db/pool');

const getDashboardStats = async () => {
  const query = `
    SELECT
      COUNT(*) AS total_enquiries,
      COUNT(*) FILTER (WHERE status = 'new') AS new_enquiries,
      COUNT(*) FILTER (WHERE status = 'contacted') AS contacted_enquiries,
      COUNT(*) FILTER (WHERE status = 'converted') AS converted_enquiries,
      COUNT(*) FILTER (WHERE status = 'lost') AS lost_enquiries,

      COUNT(*) FILTER (WHERE lead_temperature = 'hot') AS hot_leads,
      COUNT(*) FILTER (WHERE lead_temperature = 'warm') AS warm_leads,
      COUNT(*) FILTER (WHERE lead_temperature = 'cold') AS cold_leads,

      (
        SELECT COUNT(*)
        FROM tasks
        WHERE status != 'completed'
          AND due_date < NOW()
      ) AS overdue_tasks,

      (
        SELECT COUNT(*)
        FROM tasks
        WHERE DATE(due_date) = CURRENT_DATE
      ) AS today_followups
    FROM enquiries;
  `;

  const result = await pool.query(query);
  return result.rows[0];
};

module.exports = {
  getDashboardStats,
};