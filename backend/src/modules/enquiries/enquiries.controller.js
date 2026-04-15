const enquiriesService = require('./enquiries.service');

const createEnquiry = async (req, res) => {
  try {
    console.log('CREATE ENQUIRY BODY:', req.body);
    const enquiry = await enquiriesService.createEnquiry(req.body);

    res.status(201).json({
      message: 'Enquiry created successfully',
      data: enquiry,
    });
  } catch (error) {
    res.status(400).json({
      message: error.message || 'Failed to create enquiry',
    });
  }
};

const getAllEnquiries = async (req, res) => {
  try {
    const userHeader = req.headers['user'];
    const user = userHeader ? JSON.parse(userHeader) : null;

    const enquiries = await enquiriesService.getAllEnquiries(user);

    res.status(200).json({
      message: 'Enquiries fetched successfully',
      data: enquiries,
    });
  } catch (error) {
    res.status(500).json({
      message: error.message || 'Failed to fetch enquiries',
    });
  }
};

const updateEnquiryStatus = async (req, res) => {
  try {
    const userHeader = req.headers['user'];
    const user = userHeader ? JSON.parse(userHeader) : null;

    const enquiry = await enquiriesService.updateEnquiryStatus(
      req.params.id,
      req.body.status,
      user,
    );

    res.status(200).json({
      message: 'Enquiry status updated successfully',
      data: enquiry,
    });
  } catch (error) {
    res.status(400).json({
      message: error.message || 'Failed to update enquiry status',
    });
  }
};

const assignEnquiry = async (req, res) => {
  try {
    const userHeader = req.headers['user'];
    const user = userHeader ? JSON.parse(userHeader) : null;

    const enquiry = await enquiriesService.assignEnquiry(
      req.params.id,
      req.body.assigned_to,
      user,
    );

    res.status(200).json({
      message: 'Enquiry assigned successfully',
      data: enquiry,
    });
  } catch (error) {
    res.status(400).json({
      message: error.message || 'Failed to assign enquiry',
    });
  }
};

const updateLeadTemperature = async (req, res) => {
  try {
    const userHeader = req.headers['user'];
    const user = userHeader ? JSON.parse(userHeader) : null;

    const enquiry = await enquiriesService.updateLeadTemperature(
      req.params.id,
      req.body.lead_temperature,
      user,
    );

    res.status(200).json({
      message: 'Lead temperature updated successfully',
      data: enquiry,
    });
  } catch (error) {
    res.status(400).json({
      message: error.message || 'Failed to update lead temperature',
    });
  }
};

const updateOutcome = async (req, res) => {
  try {
    const userHeader = req.headers['user'];
    const user = userHeader ? JSON.parse(userHeader) : null;

    const enquiry = await enquiriesService.updateOutcome(
      req.params.id,
      req.body.outcome,
      user,
    );

    res.status(200).json({
      message: 'Outcome updated successfully',
      data: enquiry,
    });
  } catch (error) {
    res.status(400).json({
      message: error.message || 'Failed to update outcome',
    });
  }
};

module.exports = {
  createEnquiry,
  getAllEnquiries,
  updateEnquiryStatus,
  updateOutcome,
  updateLeadTemperature,
  assignEnquiry,
};