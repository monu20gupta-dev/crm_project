const tasksService = require('./tasks.service');

const createTask = async (req, res) => {
  try {
    const task = await tasksService.createTask(req.body);

    res.status(201).json({
      message: 'Task created successfully',
      data: task,
    });
  } catch (error) {
    res.status(400).json({
      message: error.message || 'Failed to create task',
    });
  }
};

const getTasksByEnquiryId = async (req, res) => {
  try {
    const tasks = await tasksService.getTasksByEnquiryId(req.params.enquiryId);

    res.status(200).json({
      message: 'Tasks fetched successfully',
      data: tasks,
    });
  } catch (error) {
    res.status(500).json({
      message: error.message || 'Failed to fetch tasks',
    });
  }
};

const updateTaskStatus = async (req, res) => {
  try {
    const task = await tasksService.updateTaskStatus(
      req.params.id,
      req.body.status,
    );

    res.status(200).json({
      message: 'Task status updated successfully',
      data: task,
    });
  } catch (error) {
    res.status(400).json({
      message: error.message || 'Failed to update task status',
    });
  }
};

module.exports = {
  createTask,
  getTasksByEnquiryId,
  updateTaskStatus,
};