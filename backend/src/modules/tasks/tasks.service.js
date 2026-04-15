const tasksRepository = require('./tasks.repository');

const createTask = async (payload) => {
  if (!payload.enquiry_id || !payload.title || !payload.due_date) {
    throw new Error('enquiry_id, title and due_date are required');
  }

  return tasksRepository.createTask({
    ...payload,
    priority: payload.priority || 'medium',
  });
};

const getTasksByEnquiryId = async (enquiryId) => {
  return tasksRepository.getTasksByEnquiryId(enquiryId);
};

const updateTaskStatus = async (id, status) => {
  if (!id || !status) {
    throw new Error('id and status are required');
  }

  return tasksRepository.updateTaskStatus(id, status);
};

module.exports = {
  createTask,
  getTasksByEnquiryId,
  updateTaskStatus,
};