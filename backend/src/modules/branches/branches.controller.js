const branchesService = require('./branches.service');

const getAllBranches = async (req, res) => {
  try {
    const branches = await branchesService.getAllBranches();

    res.status(200).json({
      message: 'Branches fetched successfully',
      data: branches,
    });
  } catch (error) {
    res.status(500).json({
      message: error.message || 'Failed to fetch branches',
    });
  }
};

module.exports = {
  getAllBranches,
};