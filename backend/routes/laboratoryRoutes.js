
'use strict';

const express = require('express');

const router = express.Router();

const laboratoryController = require(
    '../controllers/laboratoryController'
);

const upload = require('../middleware/upload');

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
// GET APPROVED LABORATORIES
// =====================================================

router.get(
    '/approved',
    laboratoryController.getApprovedLaboratories
);

// =====================================================
// GET VERIFICATION REQUESTS
// =====================================================

router.get(
    '/verification-requests',
    laboratoryController.getVerificationRequests
);

// =====================================================
// GET VERIFIED PRODUCTS
// =====================================================

router.get(
    '/verified-products',
    laboratoryController.getVerifiedProducts
);

// =====================================================
// PRE-VALIDATE LABORATORY PDF
// Called immediately after file selection.
// Does not save or hash the PDF.
// =====================================================

router.post(
    '/validate-report',
    upload.single('labReport'),
    laboratoryController.validateLabReport
);

// =====================================================
// UPLOAD LABORATORY REPORT
// =====================================================

router.post(
    '/report/:productId',
    upload.single('labReport'),
    laboratoryController.uploadLabReport
);

// =====================================================
// GET LABORATORY REPORT
// =====================================================

router.get(
    '/report/:productId',
    laboratoryController.getLabReport
);

// =====================================================
// SUBMIT PRODUCT VERIFICATION
// =====================================================

router.put(
    '/verify/:productId',
    laboratoryController.verifyProduct
);

module.exports = router;
