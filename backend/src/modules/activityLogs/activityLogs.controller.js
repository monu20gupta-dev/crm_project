const activityLogsService = require('./activityLogs.service');

const createActivityLog = async (req, res) => {
  try {
    const log = await activityLogsService.createActivityLog(req.body);

    res.status(201).json({
      message: 'Activity log created successfully',
      data: log,
    });
  } catch (error) {
    res.status(400).json({
      message: error.message || 'Failed to create activity log',
    });
  }
};

const getActivityLogsByEnquiryId = async (req, res) => {
  try {
    const logs = await activityLogsService.getActivityLogsByEnquiryId(
      req.params.enquiryId,
    );

    res.status(200).json({
      message: 'Activity logs fetched successfully',
      data: logs,
    });
  } catch (error) {
    res.status(500).json({
      message: error.message || 'Failed to fetch activity logs',
    });
  }
};

module.exports = {
  createActivityLog,
  getActivityLogsByEnquiryId,
};