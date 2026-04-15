const express = require('express');
const coursesController = require('./courses.controller');

const router = express.Router();

router.get('/', coursesController.getAllCourses);

module.exports = router;