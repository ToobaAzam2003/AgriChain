'use strict';

const bcrypt = require('bcryptjs');
const mongoose = require('mongoose');
const Laboratory = require('../models/Laboratory');
const Product = require('../models/Product');

// =====================================================
// REGISTER LABORATORY
// =====================================================

exports.registerLaboratory = async (req, res) => {
    try {
        const {
            fullName,
            email,
            password,
            labAccreditationNumber,
            labLocation,
            contactNumber
        } = req.body;

        // =====================================================
        // VALIDATION
        // =====================================================

        if (
            !fullName ||
            !email ||
            !password ||
            !labAccreditationNumber ||
            !labLocation ||
            !contactNumber
        ) {
            return res.status(400).json({
                success: false,
                message: 'All fields are required.'
            });
        }

        // =====================================================
        // CHECK EXISTING EMAIL
        // =====================================================

        const existingLaboratory = await Laboratory.findOne({
            email: email.trim().toLowerCase()
        });

        if (existingLaboratory) {
            return res.status(400).json({
                success: false,
                message: 'Email is already registered.'
            });
        }

        // =====================================================
        // CHECK ACCREDITATION NUMBER
        // =====================================================

        const existingAccreditation = await Laboratory.findOne({
            labAccreditationNumber: labAccreditationNumber.trim()
        });

        if (existingAccreditation) {
            return res.status(400).json({
                success: false,
                message: 'Laboratory accreditation number already exists.'
            });
        }

        // =====================================================
        // HASH PASSWORD
        // =====================================================

        const passwordHash = await bcrypt.hash(password, 10);

        /*
         * We create the MongoDB ID first and use the same value as
         * laboratoryID. Later, the blockchain developer can use this
         * laboratoryID when calling RegisterLaboratory.
         */

        const mongoID = new mongoose.Types.ObjectId();
        const laboratoryID = mongoID.toString();

        // =====================================================
        // SAVE LABORATORY IN MONGODB
        // =====================================================

        const laboratory = new Laboratory({
            _id: mongoID,
            laboratoryID,
            fullName: fullName.trim(),
            email: email.trim().toLowerCase(),
            passwordHash,
            labAccreditationNumber:
                labAccreditationNumber.trim(),
            labLocation: labLocation.trim(),
            contactNumber: contactNumber.trim(),
            approvalStatus: 'Pending'
        });

        await laboratory.save();

        /*
         * BLOCKCHAIN INTEGRATION POINT
         *
         * Your classmate will later call:
         *
         * RegisterLaboratory(
         *   laboratoryID,
         *   fullName,
         *   labAccreditationNumber,
         *   labLocation,
         *   contactNumber
         * )
         *
         * through an Org2MSP Fabric gateway.
         */

        return res.status(201).json({
            success: true,
            message:
                'Laboratory registration submitted successfully. Waiting for admin approval.',
            data: {
                laboratoryID: laboratory.laboratoryID,
                fullName: laboratory.fullName,
                email: laboratory.email,
                labAccreditationNumber:
                    laboratory.labAccreditationNumber,
                labLocation: laboratory.labLocation,
                contactNumber: laboratory.contactNumber,
                approvalStatus: laboratory.approvalStatus,
                role: 'Laboratory'
            }
        });
    } catch (error) {
        console.error('Laboratory Registration Error:', error);

        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// =====================================================
// LOGIN LABORATORY
// =====================================================

exports.loginLaboratory = async (req, res) => {
    try {
        const { email, password } = req.body;

        if (!email || !password) {
            return res.status(400).json({
                success: false,
                message: 'Email and password are required.'
            });
        }

        const laboratory = await Laboratory.findOne({
            email: email.trim().toLowerCase()
        });

        if (!laboratory) {
            return res.status(401).json({
                success: false,
                message: 'Invalid email or password.'
            });
        }

        const passwordMatched = await bcrypt.compare(
            password,
            laboratory.passwordHash
        );

        if (!passwordMatched) {
            return res.status(401).json({
                success: false,
                message: 'Invalid email or password.'
            });
        }

        if (laboratory.approvalStatus === 'Pending') {
            return res.status(403).json({
                success: false,
                message:
                    'Your laboratory account is waiting for admin approval.'
            });
        }

        if (laboratory.approvalStatus === 'Rejected') {
            return res.status(403).json({
                success: false,
                message:
                    'Your laboratory registration has been rejected.'
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Laboratory login successful.',
            data: {
                laboratoryID: laboratory.laboratoryID,
                fullName: laboratory.fullName,
                email: laboratory.email,
                labAccreditationNumber:
                    laboratory.labAccreditationNumber,
                labLocation: laboratory.labLocation,
                contactNumber: laboratory.contactNumber,
                approvalStatus: laboratory.approvalStatus,
                role: 'Laboratory'
            }
        });
    } catch (error) {
        console.error('Laboratory Login Error:', error);

        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};
// =====================================================
// GET PRODUCTS WAITING FOR LABORATORY VERIFICATION
// =====================================================

exports.getVerificationRequests = async (req, res) => {
    try {
        const products = await Product.find({
            organicStatus: 'Verification Requested'
        }).sort({
            updatedAt: -1
        });

        return res.status(200).json({
            success: true,
            message:
                'Verification requests fetched successfully.',
            data: products
        });
    } catch (error) {
        console.error(
            'Get Verification Requests Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// =====================================================
// SUBMIT LABORATORY VERIFICATION
// =====================================================

exports.verifyProduct = async (req, res) => {
    try {
        const { productId } = req.params;

        const {
            laboratoryID,
            testResult,
            remarks,
            decision
        } = req.body;

        // =====================================================
        // VALIDATION
        // =====================================================

        if (
            !laboratoryID ||
            !testResult ||
            !remarks ||
            !decision
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'Laboratory ID, test result, remarks and decision are required.'
            });
        }

        if (
            decision !== 'Certified' &&
            decision !== 'Rejected'
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'Decision must be Certified or Rejected.'
            });
        }

        // =====================================================
        // VERIFY LABORATORY
        // =====================================================

        const laboratory = await Laboratory.findOne({
            laboratoryID
        });

        if (!laboratory) {
            return res.status(404).json({
                success: false,
                message: 'Laboratory not found.'
            });
        }

        if (laboratory.approvalStatus !== 'Approved') {
            return res.status(403).json({
                success: false,
                message:
                    'Only an approved laboratory can verify products.'
            });
        }

        // =====================================================
        // VERIFY PRODUCT
        // =====================================================

        const product = await Product.findById(productId);

        if (!product) {
            return res.status(404).json({
                success: false,
                message: 'Product not found.'
            });
        }

        if (
            product.organicStatus !==
            'Verification Requested'
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'This product is not waiting for verification.'
            });
        }

        // =====================================================
        // UPDATE PRODUCT IN MONGODB
        // =====================================================

        product.laboratoryID =
            laboratory.laboratoryID;

        product.laboratoryName =
            laboratory.fullName;

        product.testResult = testResult.trim();
        product.labRemarks = remarks.trim();
        product.organicStatus = decision;
        product.certificationDate = new Date();

        await product.save();

        /*
         * BLOCKCHAIN INTEGRATION POINT
         *
         * Your classmate will later connect:
         *
         * 1. SubmitTestResult(
         *      productId,
         *      laboratoryID,
         *      testResult
         *    )
         *
         * 2. ApproveCertification(...)
         *    or RejectCertification(...)
         *
         * Do not place Fabric credentials in Flutter.
         */

        return res.status(200).json({
            success: true,
            message:
                'Product verification submitted successfully.',
            data: product
        });
    } catch (error) {
        console.error(
            'Product Verification Error:',
            error
        );

        if (error.name === 'CastError') {
            return res.status(400).json({
                success: false,
                message: 'Invalid product ID.'
            });
        }

        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};