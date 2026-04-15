const express = require('express');
const branchesController = require('./branches.controller');

const router = express.Router();

router.get('/', branchesController.getAllBranches);

module.exports = router;