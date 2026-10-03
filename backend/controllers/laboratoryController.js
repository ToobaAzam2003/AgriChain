'use strict';

const bcrypt = require('bcryptjs');
const mongoose = require('mongoose');
const crypto = require('crypto');

const Laboratory = require('../models/Laboratory');
const Product = require('../models/Product');
const LabReport = require('../models/LabReport');

const { getOrg2Contract } =
    require('../gateway/fabricGatewayOrg2');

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
        // VALIDATE EMAIL FORMAT
        // =====================================================

        const emailRegex =
            /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (!emailRegex.test(email.trim())) {
            return res.status(400).json({
                success: false,
                message:
                    'Please enter a valid email address.'
            });
        }

        // =====================================================
        // VALIDATE PAKISTANI CONTACT NUMBER
        // =====================================================

        const phoneRegex =
            /^(03\d{9}|\+923\d{9})$/;

        if (!phoneRegex.test(contactNumber.trim())) {
            return res.status(400).json({
                success: false,
                message:
                    'Please enter a valid Pakistani contact number.'
            });
        }

        // =====================================================
        // CHECK EXISTING EMAIL
        // =====================================================

        const existingLaboratory =
            await Laboratory.findOne({
                email: email.trim().toLowerCase()
            });

        if (existingLaboratory) {
            return res.status(400).json({
                success: false,
                message:
                    'Email is already registered.'
            });
        }

        // =====================================================
        // CHECK ACCREDITATION NUMBER
        // =====================================================

        const existingAccreditation =
            await Laboratory.findOne({
                labAccreditationNumber:
                    labAccreditationNumber.trim()
            });

        if (existingAccreditation) {
            return res.status(400).json({
                success: false,
                message:
                    'Laboratory accreditation number already exists.'
            });
        }

        // =====================================================
        // HASH PASSWORD
        // =====================================================

        const passwordHash =
            await bcrypt.hash(password, 10);

        // =====================================================
        // CREATE LABORATORY ID
        // =====================================================

        const mongoID =
            new mongoose.Types.ObjectId();

        const laboratoryID =
            mongoID.toString();

        // =====================================================
        // SAVE LABORATORY IN MONGODB
        // =====================================================

        const laboratory = new Laboratory({
            _id: mongoID,

            laboratoryID,

            fullName:
                fullName.trim(),

            email:
                email.trim().toLowerCase(),

            passwordHash,

            labAccreditationNumber:
                labAccreditationNumber.trim(),

            labLocation:
                labLocation.trim(),

            contactNumber:
                contactNumber.trim(),

            approvalStatus:
                'Pending'
        });

        await laboratory.save();

        return res.status(201).json({
            success: true,

            message:
                'Laboratory registration submitted successfully. Waiting for admin approval.',

            data: {
                laboratoryID:
                    laboratory.laboratoryID,

                fullName:
                    laboratory.fullName,

                email:
                    laboratory.email,

                labAccreditationNumber:
                    laboratory.labAccreditationNumber,

                labLocation:
                    laboratory.labLocation,

                contactNumber:
                    laboratory.contactNumber,

                approvalStatus:
                    laboratory.approvalStatus,

                role:
                    'Laboratory'
            }
        });

    } catch (error) {
        console.error(
            'Laboratory Registration Error:',
            error
        );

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
        const {
            email,
            password
        } = req.body;

        if (!email || !password) {
            return res.status(400).json({
                success: false,
                message:
                    'Email and password are required.'
            });
        }

        const laboratory =
            await Laboratory.findOne({
                email:
                    email.trim().toLowerCase()
            });

        if (!laboratory) {
            return res.status(401).json({
                success: false,
                message:
                    'Invalid email or password.'
            });
        }

        const passwordMatched =
            await bcrypt.compare(
                password,
                laboratory.passwordHash
            );

        if (!passwordMatched) {
            return res.status(401).json({
                success: false,
                message:
                    'Invalid email or password.'
            });
        }

        if (
            laboratory.approvalStatus ===
            'Pending'
        ) {
            return res.status(403).json({
                success: false,
                message:
                    'Your laboratory account is waiting for admin approval.'
            });
        }

        if (
            laboratory.approvalStatus ===
            'Rejected'
        ) {
            return res.status(403).json({
                success: false,
                message:
                    'Your laboratory registration has been rejected.'
            });
        }

        return res.status(200).json({
            success: true,

            message:
                'Laboratory login successful.',

            data: {
                laboratoryID:
                    laboratory.laboratoryID,

                fullName:
                    laboratory.fullName,

                email:
                    laboratory.email,

                labAccreditationNumber:
                    laboratory.labAccreditationNumber,

                labLocation:
                    laboratory.labLocation,

                contactNumber:
                    laboratory.contactNumber,

                approvalStatus:
                    laboratory.approvalStatus,

                role:
                    'Laboratory'
            }
        });

    } catch (error) {
        console.error(
            'Laboratory Login Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message:
                error.message
        });
    }
};


// =====================================================
// GET APPROVED LABORATORIES
// =====================================================

exports.getApprovedLaboratories = async (req, res) => {
    try {
        const laboratories =
            await Laboratory.find({
                approvalStatus:
                    'Approved'
            })
            .select(
                'laboratoryID fullName labAccreditationNumber labLocation contactNumber'
            )
            .sort({
                fullName: 1
            });

        return res.status(200).json({
            success: true,

            message:
                'Approved laboratories fetched successfully.',

            data:
                laboratories
        });

    } catch (error) {
        console.error(
            'Get Approved Laboratories Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message:
                error.message
        });
    }
};


// =====================================================
// GET PRODUCTS WAITING FOR THIS LABORATORY
// =====================================================

exports.getVerificationRequests = async (req, res) => {
    try {
        const {
            laboratoryID
        } = req.query;

        // =====================================================
        // VALIDATE LABORATORY ID
        // =====================================================

        if (
            !laboratoryID ||
            laboratoryID.trim() === ''
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'Laboratory ID is required.'
            });
        }

        // =====================================================
        // VERIFY LABORATORY EXISTS
        // =====================================================

        const laboratory =
            await Laboratory.findOne({
                laboratoryID:
                    laboratoryID.trim()
            });

        if (!laboratory) {
            return res.status(404).json({
                success: false,
                message:
                    'Laboratory not found.'
            });
        }

        // =====================================================
        // VERIFY LABORATORY IS APPROVED
        // =====================================================

        if (
            laboratory.approvalStatus !==
            'Approved'
        ) {
            return res.status(403).json({
                success: false,
                message:
                    'Only an approved laboratory can view verification requests.'
            });
        }

        // =====================================================
        // GET ONLY PRODUCTS ASSIGNED TO THIS LAB
        // =====================================================

        const products =
            await Product.find({
                organicStatus:
                    'Verification Requested',

                laboratoryID:
                    laboratory.laboratoryID

            }).sort({
                updatedAt:
                    -1
            });

        return res.status(200).json({
            success: true,

            message:
                'Verification requests fetched successfully.',

            data:
                products
        });

    } catch (error) {
        console.error(
            'Get Verification Requests Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message:
                error.message
        });
    }
};

// =====================================================
// GET VERIFIED PRODUCTS FOR THIS LABORATORY
// =====================================================

exports.getVerifiedProducts = async (req, res) => {
    try {
        const {
            laboratoryID
        } = req.query;

        // =====================================================
        // VALIDATE LABORATORY ID
        // =====================================================

        if (
            !laboratoryID ||
            laboratoryID.trim() === ''
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'Laboratory ID is required.'
            });
        }

        // =====================================================
        // VERIFY LABORATORY EXISTS
        // =====================================================

        const laboratory =
            await Laboratory.findOne({
                laboratoryID:
                    laboratoryID.trim()
            });

        if (!laboratory) {
            return res.status(404).json({
                success: false,
                message:
                    'Laboratory not found.'
            });
        }

        // =====================================================
        // VERIFY LABORATORY IS APPROVED
        // =====================================================

        if (
            laboratory.approvalStatus !==
            'Approved'
        ) {
            return res.status(403).json({
                success: false,
                message:
                    'Only an approved laboratory can view verified products.'
            });
        }

        // =====================================================
        // GET CERTIFIED + REJECTED PRODUCTS
        // BELONGING TO THIS LABORATORY
        // =====================================================

        const products =
            await Product.find({
                laboratoryID:
                    laboratory.laboratoryID,

                organicStatus: {
                    $in: [
                        'Certified',
                        'Rejected'
                    ]
                }
            }).sort({
                updatedAt: -1
            });

        return res.status(200).json({
            success: true,

            message:
                'Verified products fetched successfully.',

            data:
                products
        });

    } catch (error) {
        console.error(
            'Get Verified Products Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message:
                error.message
        });
    }
};


// =====================================================
// UPLOAD LABORATORY REPORT
// =====================================================

exports.uploadLabReport = async (req, res) => {
    try {
        const {
            productId
        } = req.params;

        const {
            laboratoryID
        } = req.body;

        // =====================================================
        // VALIDATE LABORATORY ID
        // =====================================================

        if (
            !laboratoryID ||
            laboratoryID.trim() === ''
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'Laboratory ID is required.'
            });
        }

        // =====================================================
        // VALIDATE PDF FILE
        // =====================================================

        if (!req.file) {
            return res.status(400).json({
                success: false,
                message:
                    'Please upload a PDF laboratory report.'
            });
        }

        // =====================================================
        // VERIFY LABORATORY
        // =====================================================

        const laboratory =
            await Laboratory.findOne({
                laboratoryID:
                    laboratoryID.trim()
            });

        if (!laboratory) {
            return res.status(404).json({
                success: false,
                message:
                    'Laboratory not found.'
            });
        }

        if (
            laboratory.approvalStatus !==
            'Approved'
        ) {
            return res.status(403).json({
                success: false,
                message:
                    'Only an approved laboratory can upload reports.'
            });
        }

        // =====================================================
        // VERIFY PRODUCT
        // =====================================================

        const product =
            await Product.findById(productId);

        if (!product) {
            return res.status(404).json({
                success: false,
                message:
                    'Product not found.'
            });
        }

        // =====================================================
        // CHECK PRODUCT LABORATORY ASSIGNMENT
        // =====================================================

        if (
            product.laboratoryID !==
            laboratory.laboratoryID
        ) {
            return res.status(403).json({
                success: false,
                message:
                    'This product is assigned to another laboratory.'
            });
        }

        // =====================================================
        // CHECK PRODUCT STATUS
        // =====================================================

        if (
            product.organicStatus !==
            'Verification Requested'
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'A laboratory report can only be uploaded for a product awaiting verification.'
            });
        }

        // =====================================================
        // CALCULATE SHA-256 HASH
        // =====================================================

        const fileHash =
            crypto
                .createHash('sha256')
                .update(req.file.buffer)
                .digest('hex');

        // =====================================================
        // REMOVE PREVIOUS REPORT
        // =====================================================

        await LabReport.deleteMany({
            productID:
                productId,

            laboratoryID:
                laboratory.laboratoryID
        });

        // =====================================================
        // SAVE REPORT IN MONGODB
        // =====================================================

        const labReport =
            new LabReport({
                productID:
                    productId,

                laboratoryID:
                    laboratory.laboratoryID,

                fileName:
                    req.file.originalname,

                contentType:
                    req.file.mimetype,

                fileData:
                    req.file.buffer,

                fileHash:
                    fileHash
            });

        await labReport.save();

        // =====================================================
        // SUCCESS RESPONSE
        // =====================================================

        return res.status(201).json({
            success: true,

            message:
                'Laboratory report uploaded successfully.',

            data: {
                reportID:
                    labReport._id.toString(),

                productID:
                    productId,

                laboratoryID:
                    laboratory.laboratoryID,

                fileName:
                    labReport.fileName,

                contentType:
                    labReport.contentType,

                fileHash:
                    labReport.fileHash,

                uploadedAt:
                    labReport.uploadedAt
            }
        });

    } catch (error) {
        console.error(
            'Lab Report Upload Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message:
                error.message
        });
    }
};


// =====================================================
// SUBMIT LABORATORY VERIFICATION
// =====================================================

exports.verifyProduct = async (req, res) => {
    try {
        const {
            productId
        } = req.params;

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

        const laboratory =
            await Laboratory.findOne({
                laboratoryID:
                    laboratoryID.trim()
            });

        if (!laboratory) {
            return res.status(404).json({
                success: false,
                message:
                    'Laboratory not found.'
            });
        }

        if (
            laboratory.approvalStatus !==
            'Approved'
        ) {
            return res.status(403).json({
                success: false,
                message:
                    'Only an approved laboratory can verify products.'
            });
        }

        // =====================================================
        // VERIFY PRODUCT
        // =====================================================

        const product =
            await Product.findById(productId);

        if (!product) {
            return res.status(404).json({
                success: false,
                message:
                    'Product not found.'
            });
        }

        // =====================================================
        // CHECK PRODUCT STATUS
        // =====================================================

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
        // CHECK PRODUCT LABORATORY ASSIGNMENT
        // =====================================================

        if (
            product.laboratoryID !==
            laboratory.laboratoryID
        ) {
            return res.status(403).json({
                success: false,
                message:
                    'This product is assigned to another laboratory and cannot be verified by your laboratory.'
            });
        }

        // =====================================================
        // VERIFY LAB REPORT EXISTS
        // =====================================================

        const labReport =
            await LabReport.findOne({
                productID:
                    productId,

                laboratoryID:
                    laboratory.laboratoryID
            }).sort({
                uploadedAt:
                    -1
            });

        if (!labReport) {
            return res.status(400).json({
                success: false,
                message:
                    'Please upload the laboratory PDF report before submitting verification.'
            });
        }

        // =====================================================
        // PREPARE VERIFICATION DATA
        // =====================================================

        const certificationDate =
            new Date();

        const cleanTestResult =
            testResult.trim();

        const cleanRemarks =
            remarks.trim();

        // =====================================================
        // RECORD VERIFICATION ON HYPERLEDGER FABRIC
        // =====================================================
        //
        // RecordVerification expects 12 arguments:
        //
        // 1. productID
        // 2. productName
        // 3. category
        // 4. producerID
        // 5. farmLocation
        // 6. harvestDate
        // 7. laboratoryID
        // 8. testResult
        // 9. decision
        // 10. remarks
        // 11. verificationDate
        // 12. labReportHash
        //
        // The PDF itself remains in MongoDB.
        // Only its SHA-256 hash is stored on Fabric.
        //
        // =====================================================

        let gateway;
        let blockchainHash;

        try {
            const connection =
                await getOrg2Contract();

            gateway =
                connection.gateway;

            const contract =
                connection.contract;

            const submittedTransaction =
                await contract.submitAsync(
                    'RecordVerification',
                    {
                        arguments: [
                            productId,
                            product.productName,
                            product.category,
                            product.producerID,
                            product.farmLocation,
                            product.harvestDate,
                            laboratory.laboratoryID,
                            cleanTestResult,
                            decision,
                            cleanRemarks,
                            certificationDate.toISOString(),
                            labReport.fileHash
                        ]
                    }
                );

            blockchainHash =
                submittedTransaction
                    .getTransactionId();

            await submittedTransaction
                .getResult();

        } catch (fabricError) {
            console.error(
                'Fabric Verification Error:',
                fabricError
            );

            return res.status(500).json({
                success: false,

                message:
                    'Blockchain verification failed. MongoDB product status was not changed.',

                error:
                    fabricError.message
            });

        } finally {
            if (gateway) {
                gateway.close();
            }
        }

        // =====================================================
        // UPDATE PRODUCT IN MONGODB
        // =====================================================

        product.laboratoryID =
            laboratory.laboratoryID;

        product.laboratoryName =
            laboratory.fullName;

        product.testResult =
            cleanTestResult;

        product.labRemarks =
            cleanRemarks;

        product.organicStatus =
            decision;

        product.certificationDate =
            certificationDate;

        product.blockchainHash =
            blockchainHash;

        await product.save();

        // =====================================================
        // SUCCESS RESPONSE
        // =====================================================

        return res.status(200).json({
            success: true,

            message:
                'Product verification submitted successfully.',

            data:
                product
        });

    } catch (error) {
        console.error(
            'Product Verification Error:',
            error
        );

        if (
            error.name ===
            'CastError'
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'Invalid product ID.'
            });
        }

        return res.status(500).json({
            success: false,
            message:
                error.message
        });
    }
};


// =====================================================
// VIEW / DOWNLOAD LABORATORY REPORT
// =====================================================

exports.getLabReport = async (req, res) => {
    try {
        const {
            productId
        } = req.params;

        // =====================================================
        // VALIDATE PRODUCT ID
        // =====================================================

        if (!productId) {
            return res.status(400).json({
                success: false,
                message:
                    'Product ID is required.'
            });
        }

        // =====================================================
        // FIND LATEST LABORATORY REPORT
        // =====================================================

        const labReport =
            await LabReport.findOne({
                productID:
                    productId
            }).sort({
                uploadedAt:
                    -1
            });

        // =====================================================
        // REPORT NOT FOUND
        // =====================================================

        if (!labReport) {
            return res.status(404).json({
                success: false,
                message:
                    'Laboratory report not found.'
            });
        }

        // =====================================================
        // SEND PDF
        // =====================================================

        res.setHeader(
            'Content-Type',
            labReport.contentType ||
                'application/pdf'
        );

        res.setHeader(
            'Content-Disposition',
            `inline; filename="${labReport.fileName}"`
        );

        res.setHeader(
            'Content-Length',
            labReport.fileData.length
        );

        return res
            .status(200)
            .send(labReport.fileData);

    } catch (error) {
        console.error(
            'Get Laboratory Report Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message:
                'Failed to retrieve laboratory report.',
            error:
                error.message
        });
    }
};
