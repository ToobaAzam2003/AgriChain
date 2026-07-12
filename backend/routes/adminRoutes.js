console.log("adminRoutes loaded");

'use strict';

const express = require('express');

const router = express.Router();

const adminController = require('../controllers/adminController');

// ========================================
// TEST ROUTE
// ========================================

router.get('/', (req, res) => {

    res.json({

        success: true,

        message: 'Admin API Working'

    });

});

// ========================================
// ADMIN LOGIN
// ========================================

router.post(
    '/login',
    adminController.loginAdmin
);

// ========================================
// PENDING REQUESTS
// ========================================

router.get(
    '/pending',
    adminController.getPendingRequests
);

// ========================================
// PRODUCER
// ========================================

router.put(
    '/approve/producer/:id',
    adminController.approveProducer
);

router.put(
    '/reject/producer/:id',
    adminController.rejectProducer
);

// ========================================
// LABORATORY
// ========================================

router.put(
    '/approve/laboratory/:id',
    adminController.approveLaboratory
);

router.put(
    '/reject/laboratory/:id',
    adminController.rejectLaboratory
);

module.exports = router;