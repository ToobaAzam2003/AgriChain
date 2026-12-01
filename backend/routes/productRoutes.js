'use strict';

console.log("productRoutes loaded");

const express = require('express');
const router = express.Router();

const productController = require('../controllers/productController');

// =====================================================
// TEST ROUTE
// =====================================================

router.get('/', (req, res) => {

    res.json({

        success: true,

        message: 'Product API Working'

    });

});

// =====================================================
// REGISTER PRODUCT
// =====================================================

router.post(
    '/register',
    productController.registerProduct
);

// =====================================================
// REQUEST LAB VERIFICATION
// =====================================================
router.put(
    "/request-verification/:productId",
    productController.requestVerification
);

// =====================================================
// GET ALL PRODUCTS
// =====================================================

router.get(
    '/all',
    productController.getAllProducts
);

// =====================================================
// GET PRODUCT BY ID
// =====================================================
router.use(require('./consumerFeedbackRoutes'));

router.get(
    '/:id',
    productController.getProductById
);
module.exports = router;