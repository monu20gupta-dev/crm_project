const coursesRepository = require('./courses.repository');

const getAllCourses = async () => {
  return coursesRepository.getAllCourses();
};

module.exports = {
  getAllCourses,
};