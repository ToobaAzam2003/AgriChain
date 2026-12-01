'use strict';

const bcrypt = require('bcryptjs');
const mongoose = require('mongoose');
const crypto = require('crypto');
const { PDFDocument } = require('pdf-lib');

const Laboratory = require('../models/Laboratory');
const Product = require('../models/Product');
const LabReport = require('../models/LabReport');

const {
    getOrg2Contract
} = require('../gateway/fabricGatewayOrg2');

// =====================================================
// HELPERS
// =====================================================

function hash(bytes) {
    return crypto
        .createHash('sha256')
        .update(bytes)
        .digest('hex');
}

async function validatePDF(bytes) {
    const document = await PDFDocument.load(bytes);

    if (document.getPageCount() === 0) {
        throw new Error('The PDF contains no pages.');
    }

    // Do not save or modify the uploaded PDF.
}

function laboratoryDetails(laboratory) {
    return {
        laboratoryID: laboratory.laboratoryID,
        fullName: laboratory.fullName,
        email: laboratory.email,
        labAccreditationNumber:
            laboratory.labAccreditationNumber,
        labLocation: laboratory.labLocation,
        contactNumber: laboratory.contactNumber,
        approvalStatus: laboratory.approvalStatus,
        role: 'Laboratory'
    };
}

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

        const fields = [
            fullName,
            email,
            password,
            labAccreditationNumber,
            labLocation,
            contactNumber
        ];

        if (
            fields.some(
                value =>
                    typeof value !== 'string' ||
                    value.trim() === ''
            )
        ) {
            return res.status(400).json({
                success: false,
                message: 'All fields are required.'
            });
        }

        const cleanEmail = email.trim().toLowerCase();

        const emailRegex =
            /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (!emailRegex.test(cleanEmail)) {
            return res.status(400).json({
                success: false,
                message:
                    'Please enter a valid email address.'
            });
        }

        const phoneRegex =
            /^(03\d{9}|\+923\d{9})$/;

        if (!phoneRegex.test(contactNumber.trim())) {
            return res.status(400).json({
                success: false,
                message:
                    'Please enter a valid Pakistani contact number.'
            });
        }

        const existingEmail = await Laboratory.findOne({
            email: cleanEmail
        });

        if (existingEmail) {
            return res.status(400).json({
                success: false,
                message: 'Email is already registered.'
            });
        }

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

        const passwordHash = await bcrypt.hash(
            password,
            10
        );

        const mongoID = new mongoose.Types.ObjectId();

        const laboratory = new Laboratory({
            _id: mongoID,
            laboratoryID: mongoID.toString(),
            fullName: fullName.trim(),
            email: cleanEmail,
            passwordHash,
            labAccreditationNumber:
                labAccreditationNumber.trim(),
            labLocation: labLocation.trim(),
            contactNumber: contactNumber.trim(),
            approvalStatus: 'Pending'
        });

        await laboratory.save();

        return res.status(201).json({
            success: true,
            message:
                'Laboratory registration submitted successfully. ' +
                'Waiting for admin approval.',
            data: laboratoryDetails(laboratory)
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
        const { email, password } = req.body;

        if (
            typeof email !== 'string' ||
            email.trim() === '' ||
            typeof password !== 'string' ||
            password === ''
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'Email and password are required.'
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
                    'Your laboratory account is waiting ' +
                    'for admin approval.'
            });
        }

        if (laboratory.approvalStatus !== 'Approved') {
            return res.status(403).json({
                success: false,
                message:
                    'Your laboratory registration has been rejected.'
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Laboratory login successful.',
            data: laboratoryDetails(laboratory)
        });

    } catch (error) {
        console.error(
            'Laboratory Login Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// =====================================================
// GET APPROVED LABORATORIES
// =====================================================

exports.getApprovedLaboratories = async (req, res) => {
    try {
        const laboratories = await Laboratory.find({
            approvalStatus: 'Approved'
        })
            .select(
                'laboratoryID fullName ' +
                'labAccreditationNumber labLocation contactNumber'
            )
            .sort({ fullName: 1 });

        return res.status(200).json({
            success: true,
            message:
                'Approved laboratories fetched successfully.',
            data: laboratories
        });

    } catch (error) {
        console.error(
            'Get Approved Laboratories Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// =====================================================
// GET VERIFICATION REQUESTS FOR THIS LABORATORY
// =====================================================

exports.getVerificationRequests = async (req, res) => {
    try {
        const { laboratoryID } = req.query;

        if (
            typeof laboratoryID !== 'string' ||
            laboratoryID.trim() === ''
        ) {
            return res.status(400).json({
                success: false,
                message: 'Laboratory ID is required.'
            });
        }

        const laboratory = await Laboratory.findOne({
            laboratoryID: laboratoryID.trim()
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
                    'Only an approved laboratory ' +
                    'can view verification requests.'
            });
        }

        const products = await Product.find({
            organicStatus: 'Verification Requested',
            laboratoryID: laboratory.laboratoryID
        }).sort({ updatedAt: -1 });

        // Each product includes:
        // _id       -> Product ID
        // producerID -> Producer ID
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
// GET VERIFIED PRODUCTS FOR THIS LABORATORY
// =====================================================

exports.getVerifiedProducts = async (req, res) => {
    try {
        const { laboratoryID } = req.query;

        if (
            typeof laboratoryID !== 'string' ||
            laboratoryID.trim() === ''
        ) {
            return res.status(400).json({
                success: false,
                message: 'Laboratory ID is required.'
            });
        }

        const laboratory = await Laboratory.findOne({
            laboratoryID: laboratoryID.trim()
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
                    'Only an approved laboratory ' +
                    'can view verified products.'
            });
        }

        const products = await Product.find({
            laboratoryID: laboratory.laboratoryID,
            organicStatus: {
                $in: ['Certified', 'Rejected']
            }
        }).sort({ updatedAt: -1 });

        return res.status(200).json({
            success: true,
            message:
                'Verified products fetched successfully.',
            data: products
        });

    } catch (error) {
        console.error(
            'Get Verified Products Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// =====================================================
// UPLOAD LABORATORY PDF WITHOUT MODIFICATION
// =====================================================

exports.uploadLabReport = async (req, res) => {
    try {
        const { productId } = req.params;
        const { laboratoryID } = req.body;

        if (!mongoose.isValidObjectId(productId)) {
            return res.status(400).json({
                success: false,
                message: 'A valid product ID is required.'
            });
        }

        if (
            typeof laboratoryID !== 'string' ||
            laboratoryID.trim() === ''
        ) {
            return res.status(400).json({
                success: false,
                message: 'Laboratory ID is required.'
            });
        }

        if (
            !req.file ||
            !req.file.buffer ||
            req.file.buffer.length === 0
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'Please upload a non-empty PDF laboratory report.'
            });
        }

        const laboratory = await Laboratory.findOne({
            laboratoryID: laboratoryID.trim()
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
                    'Only an approved laboratory can upload reports.'
            });
        }

        const product = await Product.findById(productId);

        if (!product) {
            return res.status(404).json({
                success: false,
                message: 'Product not found.'
            });
        }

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

        if (
            product.organicStatus !==
            'Verification Requested'
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'A report can only be uploaded for a product ' +
                    'awaiting verification.'
            });
        }

        try {
            await validatePDF(req.file.buffer);
        } catch (_) {
            return res.status(400).json({
                success: false,
                message:
                    'Please select a readable, unencrypted PDF ' +
                    'with at least one page.'
            });
        }

        const fileHash = hash(req.file.buffer);

        await LabReport.deleteMany({
            productID: productId,
            laboratoryID: laboratory.laboratoryID
        });

        const labReport = new LabReport({
            productID: productId,
            laboratoryID: laboratory.laboratoryID,
            fileName: req.file.originalname,
            contentType: 'application/pdf',

            // Store the original uploaded bytes.
            fileData: req.file.buffer,
            fileHash
        });

        await labReport.save();

        return res.status(201).json({
            success: true,
            message:
                'Laboratory report uploaded successfully.',
            data: {
                reportID: labReport._id.toString(),
                productID: productId,
                producerID: product.producerID,
                laboratoryID: laboratory.laboratoryID,
                fileName: labReport.fileName,
                contentType: labReport.contentType,
                fileHash: labReport.fileHash,
                uploadedAt: labReport.uploadedAt
            }
        });

    } catch (error) {
        console.error(
            'Lab Report Upload Error:',
            error
        );

        return res.status(
            error.name === 'CastError' ? 400 : 500
        ).json({
            success: false,
            message: error.message
        });
    }
};

// =====================================================
// SUBMIT LABORATORY VERIFICATION
// =====================================================

exports.verifyProduct = async (req, res) => {
    let committedTransactionID;

    try {
        const { productId } = req.params;

        const {
            laboratoryID,
            testResult,
            remarks,
            decision
        } = req.body;

        if (!mongoose.isValidObjectId(productId)) {
            return res.status(400).json({
                success: false,
                message: 'A valid product ID is required.'
            });
        }

        const requiredValues = [
            laboratoryID,
            testResult,
            remarks,
            decision
        ];

        if (
            requiredValues.some(
                value =>
                    typeof value !== 'string' ||
                    value.trim() === ''
            )
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'Laboratory ID, test result, remarks ' +
                    'and decision are required.'
            });
        }

        const cleanLaboratoryID = laboratoryID.trim();
        const cleanTestResult = testResult.trim();
        const cleanRemarks = remarks.trim();
        const cleanDecision = decision.trim();

        if (
            cleanDecision !== 'Certified' &&
            cleanDecision !== 'Rejected'
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'Decision must be Certified or Rejected.'
            });
        }

        const expectedTestResult =
            cleanDecision === 'Certified'
                ? 'Passed'
                : 'Failed';

        if (cleanTestResult !== expectedTestResult) {
            return res.status(400).json({
                success: false,
                message:
                    'Test result does not match ' +
                    'the certification decision.'
            });
        }

        const laboratory = await Laboratory.findOne({
            laboratoryID: cleanLaboratoryID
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

        const labReport = await LabReport.findOne({
            productID: productId,
            laboratoryID: laboratory.laboratoryID
        }).sort({ uploadedAt: -1 });

        if (!labReport) {
            return res.status(400).json({
                success: false,
                message:
                    'Please upload the laboratory PDF report ' +
                    'before submitting verification.'
            });
        }

        if (
            !labReport.fileData ||
            labReport.fileData.length === 0
        ) {
            return res.status(400).json({
                success: false,
                message:
                    'The uploaded laboratory PDF is empty.'
            });
        }

        // A pending report from the previous cover flow
        // must be replaced by a fresh original upload.
        if (labReport.coverCreatedAt) {
            return res.status(409).json({
                success: false,
                message:
                    'Please select and upload your original PDF again. ' +
                    'This pending report uses the previous cover format.'
            });
        }

        if (hash(labReport.fileData) !== labReport.fileHash) {
            return res.status(409).json({
                success: false,
                message:
                    'Stored report integrity check failed. ' +
                    'Verification was not submitted.'
            });
        }

        const certificationDate = new Date();

        // =====================================================
        // RECORD UPLOADED PDF HASH ON FABRIC
        // =====================================================

        let gateway;
        let blockchainHash;

        try {
            const connection = await getOrg2Contract();

            gateway = connection.gateway;

            const contract = connection.contract;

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
                            cleanDecision,
                            cleanRemarks,
                            certificationDate.toISOString(),
                            labReport.fileHash
                        ]
                    }
                );

            blockchainHash =
                submittedTransaction.getTransactionId();

            await submittedTransaction.getResult();

            const commitStatus =
                await submittedTransaction.getStatus();

            if (!commitStatus.successful) {
                throw new Error(
                    'Fabric transaction was not committed ' +
                    'successfully: ' + blockchainHash
                );
            }

            committedTransactionID = blockchainHash;

        } catch (fabricError) {
            console.error(
                'Fabric Verification Error:',
                fabricError
            );

            return res.status(502).json({
                success: false,
                message:
                    'Blockchain confirmation failed. ' +
                    'MongoDB product status was not changed. ' +
                    'Check the transaction status before retrying.',
                transactionID: blockchainHash,
                error: fabricError.message
            });

        } finally {
            if (gateway) {
                try {
                    gateway.close();
                } catch (closeError) {
                    console.error(
                        'Gateway Close Error:',
                        closeError
                    );
                }
            }
        }

        // =====================================================
        // UPDATE PRODUCT AFTER SUCCESSFUL FABRIC COMMIT
        // =====================================================

        product.laboratoryID =
            laboratory.laboratoryID;

        product.laboratoryName =
            laboratory.fullName;

        product.testResult = cleanTestResult;
        product.labRemarks = cleanRemarks;
        product.organicStatus = cleanDecision;
        product.certificationDate = certificationDate;

        // blockchainHash stores the transaction ID.
        product.blockchainHash =
            committedTransactionID;

        await product.save();

        return res.status(200).json({
            success: true,
            message:
                'Product verification submitted successfully.',
            data: product,
            report: {
                reportID: labReport._id.toString(),
                fileName: labReport.fileName,
                fileHash: labReport.fileHash,
                transactionID: committedTransactionID
            }
        });

    } catch (error) {
        console.error(
            'Product Verification Error:',
            error
        );

        if (committedTransactionID) {
            return res.status(500).json({
                success: false,
                message:
                    'Verification was committed to Fabric, ' +
                    'but the MongoDB update failed. ' +
                    'Reconcile this transaction before retrying.',
                transactionID: committedTransactionID
            });
        }

        if (error.name === 'CastError') {
            return res.status(400).json({
                success: false,
                message:
                    'An invalid database ID was encountered.'
            });
        }

        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// =====================================================
// VIEW / DOWNLOAD LABORATORY REPORT
// =====================================================

exports.getLabReport = async (req, res) => {
    try {
        const { productId } = req.params;

        if (
            !productId ||
            !mongoose.isValidObjectId(productId)
        ) {
            return res.status(400).json({
                success: false,
                message: 'A valid product ID is required.'
            });
        }

        const labReport = await LabReport.findOne({
            productID: productId
        }).sort({ uploadedAt: -1 });

        if (!labReport) {
            return res.status(404).json({
                success: false,
                message: 'Laboratory report not found.'
            });
        }

        if (
            !labReport.fileData ||
            labReport.fileData.length === 0
        ) {
            return res.status(404).json({
                success: false,
                message: 'Laboratory report is empty.'
            });
        }

        if (hash(labReport.fileData) !== labReport.fileHash) {
            return res.status(409).json({
                success: false,
                message:
                    'Laboratory report integrity check failed.'
            });
        }

        const downloadName =
            `AgriChain_${productId}_Report.pdf`;

        res.setHeader(
            'Content-Type',
            'application/pdf'
        );

        res.setHeader(
            'Content-Disposition',
            `inline; filename="${downloadName}"`
        );

        res.setHeader(
            'Content-Length',
            labReport.fileData.length
        );

        res.setHeader(
            'Cache-Control',
            'no-store'
        );

        return res.status(200).send(
            labReport.fileData
        );

    } catch (error) {
        console.error(
            'Get Laboratory Report Error:',
            error
        );

        return res.status(500).json({
            success: false,
            message:
                'Failed to retrieve laboratory report.'
        });
    }
};