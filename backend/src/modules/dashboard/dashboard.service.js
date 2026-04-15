const dashboardRepository = require('./dashboard.repository');

const getDashboardStats = async () => {
  return dashboardRepository.getDashboardStats();
};

module.exports = {
  getDashboardStats,
};