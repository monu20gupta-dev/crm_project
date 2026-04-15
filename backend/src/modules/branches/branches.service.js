const branchesRepository = require('./branches.repository');

const getAllBranches = async () => {
  return branchesRepository.getAllBranches();
};

module.exports = {
  getAllBranches,
};