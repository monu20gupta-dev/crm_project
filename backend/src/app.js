const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const pool = require('./db/pool');
const enquiriesRoutes = require('./modules/enquiries/enquiries.routes');
const sourcesRoutes = require('./modules/sources/sources.routes');
const coursesRoutes = require('./modules/courses/courses.routes');
const activityLogsRoutes = require('./modules/activityLogs/activityLogs.routes');
const tasksRoutes = require('./modules/tasks/tasks.routes');
const dashboardRoutes = require('./modules/dashboard/dashboard.routes');
const authRoutes = require('./modules/auth/auth.routes');
const branchesRoutes = require('./modules/branches/branches.routes');

dotenv.config();

const app = express();

app.use(cors());
app.use(express.json());
app.use('/api/activity-logs', activityLogsRoutes);
app.use('/api/tasks', tasksRoutes);

app.get('/', (req, res) => {
  res.json({
    message: 'CRM backend is running',
  });
});

app.get('/health/db', async (req, res) => {
  try {
    const result = await pool.query('SELECT NOW()');
    res.json({
      message: 'Database connected',
      time: result.rows[0].now,
    });
  } catch (error) {
    res.status(500).json({
      message: 'Database connection failed',
      error: error.message,
    });
  }
});

app.use('/api/enquiries', enquiriesRoutes);
app.use('/api/sources', sourcesRoutes);
app.use('/api/courses', coursesRoutes);
app.use('/api/dashboard', dashboardRoutes);
app.use('/api/auth', authRoutes);
app.use('/api/branches', branchesRoutes);

module.exports = app;