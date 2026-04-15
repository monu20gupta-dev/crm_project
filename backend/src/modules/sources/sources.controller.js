const sourcesService = require('./sources.service');

const getAllSources = async (req, res) => {
  try {
    const sources = await sourcesService.getAllSources();

    res.status(200).json({
      message: 'Sources fetched successfully',
      data: sources,
    });
  } catch (error) {
    res.status(500).json({
      message: error.message || 'Failed to fetch sources',
    });
  }
};

module.exports = {
  getAllSources,
};