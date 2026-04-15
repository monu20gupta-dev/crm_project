const activityLogsRepository = require('./activityLogs.repository');

const createActivityLog = async (payload) => {
  if (!payload.enquiry_id || !payload.outcome) {
    throw new Error('enquiry_id and outcome are required');
  }

  return activityLogsRepository.createActivityLog(payload);
};

const getActivityLogsByEnquiryId = async (enquiryId) => {
  return activityLogsRepository.getActivityLogsByEnquiryId(enquiryId);
};

module.exports = {
  createActivityLog,
  getActivityLogsByEnquiryId,
};