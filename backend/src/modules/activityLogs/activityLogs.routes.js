const express = require('express');
const activityLogsController = require('./activityLogs.controller');

const router = express.Router();

router.post('/', activityLogsController.createActivityLog);
router.get('/:enquiryId', activityLogsController.getActivityLogsByEnquiryId);

module.exports = router;