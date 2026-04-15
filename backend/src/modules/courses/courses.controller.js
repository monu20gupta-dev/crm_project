const coursesService = require('./courses.service');

const getAllCourses = async (req, res) => {
  try {
    const courses = await coursesService.getAllCourses();

    res.status(200).json({
      message: 'Courses fetched successfully',
      data: courses,
    });
  } catch (error) {
    res.status(500).json({
      message: error.message || 'Failed to fetch courses',
    });
  }
};

module.exports = {
  getAllCourses,
};