require('dotenv').config();   // 👈 ADD THIS

const app = require('./app');
const env = require('./config/env');
const testConnection = require('./db/testConnection');

app.listen(env.port, async () => {
  console.log(`Server running on port ${env.port}`);
  await testConnection();
});