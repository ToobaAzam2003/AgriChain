'use strict';

const express = require('express');
const router = express.Router();

const laboratoryController = require(
    '../controllers/laboratoryController'
);

// =====================================================
// TEST LABORATORY API
// =====================================================

router.get('/', (req, res) => {
    return res.status(200).json({
        success: true,
        message: 'Laboratory API Working'
    });
});

// =====================================================
// REGISTER LABORATORY
// =====================================================

router.post(
    '/register',
    laboratoryController.registerLaboratory
);

// =====================================================
// LOGIN LABORATORY
// =====================================================

router.post(
    '/login',
    laboratoryController.loginLaboratory
);
// =====================================================
// GET VERIFICATION REQUESTS
// =====================================================

router.get(
    '/verification-requests',
    laboratoryController.getVerificationRequests
);

// =====================================================
// SUBMIT PRODUCT VERIFICATION
// =====================================================

router.put(
    '/verify/:productId',
    laboratoryController.verifyProduct
);
module.exports = router;