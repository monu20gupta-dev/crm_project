const express = require('express');
const sourcesController = require('./sources.controller');

const router = express.Router();

router.get('/', sourcesController.getAllSources);

module.exports = router;