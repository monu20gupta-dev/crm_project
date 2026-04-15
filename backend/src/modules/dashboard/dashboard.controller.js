const dashboardService = require('./dashboard.service');

const getDashboardStats = async (req, res) => {
  try {
    const stats = await dashboardService.getDashboardStats();

    res.status(200).json({
      message: 'Dashboard stats fetched successfully',
      data: stats,
    });
  } catch (error) {
    res.status(500).json({
      message: error.message || 'Failed to fetch dashboard stats',
    });
  }
};

module.exports = {
  getDashboardStats,
};