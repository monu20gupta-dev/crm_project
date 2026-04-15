const express = require('express');
const enquiriesController = require('./enquiries.controller');

const router = express.Router();

router.post('/', enquiriesController.createEnquiry);
router.get('/', enquiriesController.getAllEnquiries);
router.patch('/:id/status', enquiriesController.updateEnquiryStatus);
router.patch('/:id/assign', enquiriesController.assignEnquiry);
router.patch('/:id/temperature', enquiriesController.updateLeadTemperature);
router.patch('/:id/outcome', enquiriesController.updateOutcome);

module.exports = router;