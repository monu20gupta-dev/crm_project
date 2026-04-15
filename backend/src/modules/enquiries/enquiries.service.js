const enquiriesRepository = require('./enquiries.repository');
const tasksRepository = require('../tasks/tasks.repository');

const createEnquiry = async (payload) => {
  if (!payload.student_name || !payload.phone) {
    throw new Error('student_name and phone are required');
  }

  return enquiriesRepository.createEnquiry({
    ...payload,
    lead_temperature: payload.lead_temperature || 'cold',
  });
};

const getAllEnquiries = async (user) => {
  return enquiriesRepository.getAllEnquiries({
    role: user?.role,
    user_id: user?.id,
    branch_id: user?.branch_id,
  });
};

const updateEnquiryStatus = async (id, status, user) => {
  if (!id || !status) {
    throw new Error('id and status are required');
  }

  const enquiry = await enquiriesRepository.getEnquiryBasicById(id);

  if (!enquiry) {
    throw new Error('Enquiry not found');
  }

  if (user?.role === 'admin') {
    const updated = await enquiriesRepository.updateEnquiryStatus(id, status);

    // ---------- AUTO TASK LOGIC ----------
    const now = new Date();

    if (status === 'contacted') {
      const due = new Date(now);
      due.setDate(due.getDate() + 2);

      await tasksRepository.createAutoTask({
        enquiry_id: id,
        title: 'Follow-up call',
        due_date: due,
        priority: 'medium',
      });
    }

    if (status === 'converted') {
      // no follow-up needed
    }

    if (status === 'lost') {
      // no follow-up needed
    }

    return updated;
  }

  if (user?.role === 'branch_manager') {
    if (
      enquiry.assigned_to &&
      enquiry.assigned_user_branch_id !== user.branch_id
    ) {
      throw new Error('You are not allowed to update this enquiry');
    }

    const updated = await enquiriesRepository.updateEnquiryStatus(id, status);

    // ---------- AUTO TASK LOGIC ----------
    const now = new Date();

    if (status === 'contacted') {
      const due = new Date(now);
      due.setDate(due.getDate() + 2);

      await tasksRepository.createAutoTask({
        enquiry_id: id,
        title: 'Follow-up call',
        due_date: due,
        priority: 'medium',
      });
    }

    if (status === 'converted') {
      // no follow-up needed
    }

    if (status === 'lost') {
      // no follow-up needed
    }

    return updated;
  }

  if (user?.role === 'counsellor') {
    if (enquiry.assigned_to !== user.id) {
      throw new Error('You are not allowed to update this enquiry');
    }

    const updated = await enquiriesRepository.updateEnquiryStatus(id, status);

    // ---------- AUTO TASK LOGIC ----------
    const now = new Date();

    if (status === 'contacted') {
      const due = new Date(now);
      due.setDate(due.getDate() + 2);

      await tasksRepository.createAutoTask({
        enquiry_id: id,
        title: 'Follow-up call',
        due_date: due,
        priority: 'medium',
      });
    }

    if (status === 'converted') {
      // no follow-up needed
    }

    if (status === 'lost') {
      // no follow-up needed
    }

    return updated;
  }

  throw new Error('You are not allowed to update this enquiry');
};

const assignEnquiry = async (enquiryId, assignedTo, user) => {
  if (!enquiryId || !assignedTo) {
    throw new Error('enquiryId and assignedTo are required');
  }

  const enquiry = await enquiriesRepository.getEnquiryBasicById(enquiryId);

  if (!enquiry) {
    throw new Error('Enquiry not found');
  }

  if (user?.role === 'admin') {
    return enquiriesRepository.assignEnquiry(enquiryId, assignedTo);
  }

  if (user?.role === 'branch_manager') {
    if (
      enquiry.assigned_to &&
      enquiry.assigned_user_branch_id !== user.branch_id
    ) {
      throw new Error('You are not allowed to assign this enquiry');
    }

    return enquiriesRepository.assignEnquiry(enquiryId, assignedTo);
  }

  throw new Error('You are not allowed to assign this enquiry');
};

const updateLeadTemperature = async (id, leadTemperature, user) => {
  if (!id || !leadTemperature) {
    throw new Error('id and leadTemperature are required');
  }

  const enquiry = await enquiriesRepository.getEnquiryBasicById(id);

  if (!enquiry) {
    throw new Error('Enquiry not found');
  }

  if (user?.role === 'admin') {
    return enquiriesRepository.updateLeadTemperature(id, leadTemperature);
  }

  if (user?.role === 'branch_manager') {
    if (
      enquiry.assigned_to &&
      enquiry.assigned_user_branch_id !== user.branch_id
    ) {
      throw new Error('You are not allowed to update this enquiry');
    }

    return enquiriesRepository.updateLeadTemperature(id, leadTemperature);
  }

  if (user?.role === 'counsellor') {
    if (enquiry.assigned_to !== user.id) {
      throw new Error('You are not allowed to update this enquiry');
    }

    return enquiriesRepository.updateLeadTemperature(id, leadTemperature);
  }

  throw new Error('You are not allowed to update this enquiry');
};

const updateOutcome = async (id, outcome, user) => {
  if (!id || !outcome) {
    throw new Error('id and outcome are required');
  }

  const enquiry = await enquiriesRepository.getEnquiryBasicById(id);

  if (!enquiry) {
    throw new Error('Enquiry not found');
  }

  const isAdmin = user?.role === 'admin';
  const isBranchManager = user?.role === 'branch_manager';
  const isCounsellor = user?.role === 'counsellor';

  if (isBranchManager) {
    if (
      enquiry.assigned_to &&
      enquiry.assigned_user_branch_id !== user.branch_id
    ) {
      throw new Error('You are not allowed to update this enquiry');
    }
  }

  if (isCounsellor) {
    if (enquiry.assigned_to !== user.id) {
      throw new Error('You are not allowed to update this enquiry');
    }
  }

  if (!isAdmin && !isBranchManager && !isCounsellor) {
    throw new Error('You are not allowed to update this enquiry');
  }

  const updated = await enquiriesRepository.updateOutcome(id, outcome);

  const now = new Date();

  // OUTCOME → TEMPERATURE + TASK AUTOMATION
  if (outcome === 'Very Interested') {
    await enquiriesRepository.updateLeadTemperature(id, 'hot');

    const due = new Date(now);
    due.setDate(due.getDate() + 1);

    await tasksRepository.createAutoTask({
      enquiry_id: id,
      title: 'Urgent follow-up - very interested lead',
      due_date: due,
      priority: 'high',
    });
  }

  if (outcome === 'Interested') {
    await enquiriesRepository.updateLeadTemperature(id, 'warm');

    const due = new Date(now);
    due.setDate(due.getDate() + 2);

    await tasksRepository.createAutoTask({
      enquiry_id: id,
      title: 'Follow-up - interested lead',
      due_date: due,
      priority: 'medium',
    });
  }

  if (outcome === 'Call Later') {
    await enquiriesRepository.updateLeadTemperature(id, 'warm');

    const due = new Date(now);
    due.setDate(due.getDate() + 1);

    await tasksRepository.createAutoTask({
      enquiry_id: id,
      title: 'Call back requested',
      due_date: due,
      priority: 'medium',
    });
  }

  if (outcome === 'Not Reachable') {
    await enquiriesRepository.updateLeadTemperature(id, 'cold');

    const due = new Date(now);
    due.setDate(due.getDate() + 1);

    await tasksRepository.createAutoTask({
      enquiry_id: id,
      title: 'Retry call - not reachable',
      due_date: due,
      priority: 'low',
    });
  }

  if (outcome === 'Not Interested' || outcome === 'Admitted Elsewhere') {
    await enquiriesRepository.updateLeadTemperature(id, 'lost');
  }

  return enquiriesRepository.getEnquiryById(id);
};

module.exports = {
  createEnquiry,
  getAllEnquiries,
  updateEnquiryStatus,
  assignEnquiry,
  updateLeadTemperature,
  updateOutcome
};