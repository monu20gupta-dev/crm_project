const express = require('express');
const tasksController = require('./tasks.controller');

const router = express.Router();

router.post('/', tasksController.createTask);
router.get('/:enquiryId', tasksController.getTasksByEnquiryId);
router.patch('/:id/status', tasksController.updateTaskStatus);

module.exports = router;