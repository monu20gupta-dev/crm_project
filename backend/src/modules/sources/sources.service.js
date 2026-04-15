const sourcesRepository = require('./sources.repository');

const getAllSources = async () => {
  return sourcesRepository.getAllSources();
};

module.exports = {
  getAllSources,
};