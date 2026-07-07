'use strict';

console.log("producerRoutes loaded");

const express = require('express');
const router = express.Router();

const producerController = require('../controllers/producerController');

// TEST ROUTE (IMPORTANT FOR DEBUGGING)
router.get('/test', (req, res) => {
    res.send("Producer route working");
});

// REGISTER PRODUCER
router.post('/register', producerController.registerProducer);

module.exports = router;