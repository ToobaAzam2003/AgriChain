
'use strict';

const bcrypt = require('bcryptjs');
const mongoose = require('mongoose');
const crypto = require('crypto');
const { PDFDocument } = require('pdf-lib');
const pdfjsLib = require('pdfjs-dist/legacy/build/pdf.js');

const Laboratory = require('../models/Laboratory');
const Product = require('../models/Product');
const LabReport = require('../models/LabReport');

const {
    getOrg2Contract
} = require('../gateway/fabricGatewayOrg2');

// =====================================================
// CONSTANTS
// =====================================================

const MAX_PDF_SIZE = 10 * 1024 * 1024;

const REJECTION_MESSAGE =
    'The product failed laboratory testing and/or organic compliance requirements. ' +
    'For more information, you can view the laboratory report.';

// =====================================================
// GENERAL HELPERS
// =====================================================

function hash(bytes) {
    return crypto
        .createHash('sha256')
        .update(bytes)
        .digest('hex');
}

function normalizeText(value) {
    return String(value || '')
        .replace(/\s+/g, ' ')
        .trim();
}

function isPDFFile(file) {
    return (
        file &&
        Buffer.isBuffer(file.buffer) &&
        file.buffer.length > 0 &&
        file.mimetype === 'application/pdf' &&
        file.buffer.subarray(0, 5).toString() === '%PDF-'
    );
}

function normalizeStatus(value) {
    const status = String(value || '')
        .toLowerCase()
        .replace(/[^a-z]/g, '');

    if (status === 'pass' || status === 'passed') {
        return 'Pass';
    }

    if (status === 'fail' || status === 'failed') {
        return 'Failed';
    }

    return null;
}


// =====================================================
// VALIDATE PDF CONTENT
// Reject completely empty PDFs without canvas rendering.
// =====================================================

async function validatePDF(bytes) {

    if (
        !Buffer.isBuffer(bytes) ||
        bytes.length === 0
    ) {
        throw new Error(
            'The uploaded PDF is empty.'
        );
    }

    if (bytes.length > MAX_PDF_SIZE) {
        throw new Error(
            'PDF file must not exceed 10 MB.'
        );
    }

    let pdfDocument;

    try {

        // First, check the PDF structure.
        pdfDocument = await PDFDocument.load(bytes);

    } catch (error) {

        throw new Error(
            'The PDF is invalid, corrupted, or encrypted.'
        );
    }

    if (pdfDocument.getPageCount() === 0) {
        throw new Error(
            'The PDF contains no pages.'
        );
    }

    // Extract text instead of rendering pages.
    // AgriChain reports use a fixed text-based template.
    try {

        const lines = await extractPDFText(bytes);

        const fullText = lines
            .map(line => line.text)
            .join(' ');

        // Ignore spaces, punctuation and other non-alphanumeric
        // characters when checking whether meaningful text exists.
        const meaningfulText = fullText.replace(
            /[^\p{L}\p{N}]/gu,
            ''
        );

        if (meaningfulText.length < 10) {

            throw new Error(
                'The uploaded PDF is completely empty. ' +
                'Please upload a laboratory report containing visible content.'
            );
        }

        return true;

    } catch (error) {

        if (
            error.message &&
            error.message.includes('completely empty')
        ) {
            throw error;
        }

        console.error(
            'PDF Text Validation Error:',
            error
        );

        throw new Error(
            'The PDF is invalid, corrupted, encrypted, ' +
            'or its text content could not be extracted.'
        );
    }
}


// =====================================================
// EXTRACT TEXT FROM PDF
// =====================================================

async function extractPDFText(bytes) {

    let loadingTask;

    try {

        loadingTask = pdfjsLib.getDocument({
            data: new Uint8Array(bytes),
            disableWorker: true,
            useSystemFonts: true
        });

        const pdf = await loadingTask.promise;

        const allLines = [];

        for (
            let pageNumber = 1;
            pageNumber <= pdf.numPages;
            pageNumber++
        ) {

            const page = await pdf.getPage(pageNumber);

            try {

                const content = await page.getTextContent();

                const rows = new Map();

                for (const item of content.items) {

                    if (
                        !item.str ||
                        !item.str.trim() ||
                        !item.transform
                    ) {
                        continue;
                    }

                    const x = item.transform[4];
                    const y = item.transform[5];

                    const yKey = Math.round(y * 2) / 2;

                    if (!rows.has(yKey)) {
                        rows.set(yKey, []);
                    }

                    rows.get(yKey).push({
                        x,
                        text: item.str.trim()
                    });
                }

                const sortedRows = [...rows.entries()]
                    .sort((a, b) => b[0] - a[0]);

                for (const [y, items] of sortedRows) {

                    items.sort((a, b) => a.x - b.x);

                    allLines.push({
                        pageNumber,
                        y,
                        items,
                        text: normalizeText(
                            items.map(item => item.text).join(' ')
                        )
                    });
                }

            } finally {
                page.cleanup();
            }
        }

        return allLines;

    } finally {

        if (loadingTask) {
            try {
                await loadingTask.destroy();
            } catch (error) {
                console.error(
                    'PDF text extraction cleanup error:',
                    error.message
                );
            }
        }
    }
}

// =====================================================
// FIND TABLE COLUMN POSITIONS
// =====================================================

function findColumnX(lines, heading) {

    const normalizedHeading = heading
        .toLowerCase()
        .replace(/\s+/g, ' ')
        .trim();

    for (const line of lines) {

        for (const item of line.items) {

            const normalizedText = item.text
                .toLowerCase()
                .replace(/\s+/g, ' ')
                .trim();

            if (normalizedText === normalizedHeading) {
                return item.x;
            }
        }
    }

    return null;
}
// =====================================================
// EXTRACT TEXT FROM A SPECIFIC TABLE COLUMN
// =====================================================

function getCellText(items, minX, maxX) {

    return normalizeText(
        items
            .filter(item =>
                item.x >= minX &&
                (
                    maxX === null ||
                    item.x < maxX
                )
            )
            .sort((a, b) => a.x - b.x)
            .map(item => item.text)
            .join(' ')
    );
}

// =====================================================
// PARSE REPORT TABLE
// =====================================================

function parseReportSection(
    lines,
    sectionName,
    sectionEnd,
    nameColumnHeading,
    nextColumnHeading,
    statusColumnHeading
) {

    const startIndex = lines.findIndex(line =>
        line.text.toLowerCase().includes(
            sectionName.toLowerCase()
        )
    );

    if (startIndex === -1) {
        throw new Error(
            `Required PDF section is missing: ${sectionName}`
        );
    }

    const sectionLines = [];

    for (
        let i = startIndex + 1;
        i < lines.length;
        i++
    ) {

        const text = lines[i].text.toLowerCase();

        if (
            sectionEnd.some(marker =>
                text.includes(marker.toLowerCase())
            )
        ) {
            break;
        }

        sectionLines.push(lines[i]);
    }

    const nameX = findColumnX(
        sectionLines,
        nameColumnHeading
    );

    const nextX = findColumnX(
        sectionLines,
        nextColumnHeading
    );

    const statusX = findColumnX(
        sectionLines,
        statusColumnHeading
    );
    console.log('\n========== TABLE COLUMN DEBUG ==========');
console.log('Section:', sectionName);

console.log('Expected headings:', {
    nameColumnHeading,
    nextColumnHeading,
    statusColumnHeading
});

console.log('Detected positions:', {
    nameX,
    nextX,
    statusX
});

console.log('Available PDF lines:');

sectionLines.forEach(line => {
    console.log(
        line.items.map(item => ({
            x: Number(item.x.toFixed(2)),
            text: item.text
        }))
    );
});

console.log('========================================\n');

    if (
        nameX === null ||
        nextX === null ||
        statusX === null ||
        nextX <= nameX ||
        statusX <= nextX
    ) {
        throw new Error(
            `Could not identify table columns in ${sectionName}.`
        );
    }

    const results = [];

    let candidateRows = 0;

    for (const line of sectionLines) {

        // Detect the numbered table row.
        const serial = line.items.find(item =>
            item.x < nameX &&
            /^\d+\.?$/.test(item.text.trim())
        );

        if (!serial) {
            continue;
        }

        const name = getCellText(
            line.items,
            nameX,
            nextX
        );

        if (
            !name ||
            !/[a-zA-Z]/.test(name)
        ) {
            continue;
        }

        candidateRows++;

       const statusText = line.items
    .filter(item => item.x >= statusX - 5)
    .map(item => item.text)
    .join('')
    .replace(/\s+/g, '')
    .trim();

        const status = normalizeStatus(statusText);

        if (!status) {
            throw new Error(
                `Missing or unrecognized status for "${name}" in ${sectionName}.`
            );
        }

        results.push({
            testName: name,
            status
        });
    }

    if (
        results.length === 0 ||
        results.length !== candidateRows
    ) {
        throw new Error(
            `Incomplete or unreadable results in ${sectionName}.`
        );
    }

    return results;
}

// =====================================================
// EXTRACT PRODUCT ID FROM REPORT
// =====================================================

function extractReportProductID(fullText) {

    const match = fullText.match(
        /Product\s*ID\s*:?\s*([a-f0-9]{24})/i
    );

    if (!match) {
        throw new Error(
            'Product ID could not be extracted from the PDF.'
        );
    }

    return match[1];
}

// =====================================================
// AUTOMATIC REPORT EVALUATION
// =====================================================

async function evaluateLaboratoryReport(
    bytes,
    expectedProductID
) {

    // Validate original PDF.
    await validatePDF(bytes);

    // Extract PDF text.
    const lines = await extractPDFText(bytes);

    const fullText = lines
        .map(line => line.text)
        .join('\n');

    // Verify product identity.
    const reportProductID =
        extractReportProductID(fullText);

    if (
        reportProductID.toLowerCase() !==
        String(expectedProductID).toLowerCase()
    ) {
        throw new Error(
            'The Product ID in the PDF does not match the product being verified.'
        );
    }

    // Extract laboratory tests.
    const laboratoryTests = parseReportSection(
        lines,
        'Test results',
        ['Organic compliance review'],
        'Test parameter',
        'Result',
        'Status'
    );

    // Extract organic compliance checks.
    const complianceChecks = parseReportSection(
        lines,
        'Organic compliance review',
        ['Assessment and decision'],
        'Compliance check',
        'Evidence or demo observation',
        'Status'
    );

    // Identify every failed entry.
    const failedTests = [

        ...laboratoryTests
            .filter(item => item.status === 'Failed')
            .map(item => ({
                testName: item.testName,
                section: 'Laboratory Test Results',
                status: 'Failed'
            })),

        ...complianceChecks
            .filter(item => item.status === 'Failed')
            .map(item => ({
                testName: item.testName,
                section: 'Organic Compliance Review',
                status: 'Failed'
            }))
    ];

    // Calculate decision automatically.
    const certificationDecision =
        failedTests.length > 0
            ? 'Rejected'
            : 'Certified';

    const testResult =
        certificationDecision === 'Certified'
            ? 'Passed'
            : 'Failed';

    return {
        reportProductID,

        certificationDecision,

        testResult,

        laboratoryTests,

        complianceChecks,

        failedTests,

        rejectionMessage:
            certificationDecision === 'Rejected'
                ? REJECTION_MESSAGE
                : ''
    };
}

// =====================================================
// LABORATORY DETAILS
// =====================================================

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
            fields.some(value =>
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
                message: 'Please enter a valid email address.'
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
                    'Your laboratory account is waiting for admin approval.'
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
// GET VERIFICATION REQUESTS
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
                    'Only an approved laboratory can view verification requests.'
            });
        }

        const products = await Product.find({
            organicStatus: 'Verification Requested',
            laboratoryID: laboratory.laboratoryID
        }).sort({ updatedAt: -1 });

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
// GET VERIFIED PRODUCTS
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
                    'Only an approved laboratory can view verified products.'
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
// PRE-VALIDATE LABORATORY PDF
// DOES NOT SAVE OR HASH THE PDF.
// =====================================================

exports.validateLabReport = async (req, res) => {

    try {

        console.log(
            '========== PDF PRE-VALIDATION STARTED =========='
        );

        if (!req.file || !req.file.buffer) {

            return res.status(400).json({
                success: false,
                message: 'Please select a PDF file.'
            });
        }

        const file = req.file;

        if (file.buffer.length > MAX_PDF_SIZE) {

            return res.status(400).json({
                success: false,
                message: 'PDF file must not exceed 10 MB.'
            });
        }

        if (!isPDFFile(file)) {

            return res.status(400).json({
                success: false,
                message: 'Please select a valid PDF file.'
            });
        }

        await validatePDF(file.buffer);

        console.log(
            'PDF PRE-VALIDATION SUCCESSFUL'
        );

        return res.status(200).json({
            success: true,
            message:
                'PDF is valid and contains visible content.',
            data: {
                fileName: file.originalname,
                fileSize: file.buffer.length,
                isValid: true
            }
        });

    } catch (error) {

        console.error(
            'PDF PRE-VALIDATION FAILED:',
            error.message
        );

        return res.status(400).json({
            success: false,
            message:
                error.message ||
                'PDF validation failed. Please select another file.'
        });
    }
};

// =====================================================
// UPLOAD LABORATORY PDF
// Extracts and evaluates PDF before saving.
// =====================================================

exports.uploadLabReport = async (req, res) => {

    try {

        console.log(
            '========== LAB REPORT UPLOAD STARTED =========='
        );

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

        if (!req.file || !req.file.buffer) {

            return res.status(400).json({
                success: false,
                message:
                    'Please upload a non-empty PDF laboratory report.'
            });
        }

        if (req.file.buffer.length > MAX_PDF_SIZE) {

            return res.status(400).json({
                success: false,
                message: 'PDF file must not exceed 10 MB.'
            });
        }

        if (!isPDFFile(req.file)) {

            return res.status(400).json({
                success: false,
                message: 'Please upload a valid PDF file.'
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
                    'A report can only be uploaded for a product awaiting verification.'
            });
        }

        // Validate and extract before saving.
        let reportEvaluation;

        try {

            reportEvaluation =
                await evaluateLaboratoryReport(
                    req.file.buffer,
                    product._id.toString()
                );

        } catch (validationError) {

            console.error(
                'PDF EXTRACTION FAILED:',
                validationError.message
            );

            return res.status(422).json({
                success: false,
                verificationBlocked: true,
                message:
                    validationError.message ||
                    'The PDF could not be validated or evaluated.'
            });
        }

        // Hash original PDF bytes.
        // Never hash extracted or modified text.
        const fileHash = hash(req.file.buffer);

        // Delete previous report only after successful validation.
        await LabReport.deleteMany({
            productID: productId,
            laboratoryID: laboratory.laboratoryID
        });

        const labReport = new LabReport({
            productID: productId,
            laboratoryID: laboratory.laboratoryID,
            fileName: req.file.originalname,
            contentType: 'application/pdf',
            fileData: req.file.buffer,
            fileHash
        });

        await labReport.save();

        console.log(
            'LABORATORY REPORT SAVED SUCCESSFULLY'
        );

        return res.status(201).json({
            success: true,
            message:
                'Laboratory report uploaded and evaluated successfully.',
            data: {
                reportID: labReport._id.toString(),
                productID: productId,
                producerID: product.producerID,
                laboratoryID: laboratory.laboratoryID,
                fileName: labReport.fileName,
                contentType: labReport.contentType,
                fileHash: labReport.fileHash,
                uploadedAt: labReport.uploadedAt,

                certificationDecision:
                    reportEvaluation.certificationDecision,

                testResult:
                    reportEvaluation.testResult,

                laboratoryTests:
                    reportEvaluation.laboratoryTests,

                complianceChecks:
                    reportEvaluation.complianceChecks,

                failedTests:
                    reportEvaluation.failedTests,

                rejectionMessage:
                    reportEvaluation.rejectionMessage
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
// Decision is calculated exclusively from stored PDF.
// =====================================================

exports.verifyProduct = async (req, res) => {

    let committedTransactionID;

    try {

        const { productId } = req.params;

        const {
            laboratoryID,
            remarks
        } = req.body;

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

        const cleanLaboratoryID = laboratoryID.trim();

        const cleanRemarks =
            typeof remarks === 'string'
                ? remarks.trim()
                : '';

        if (cleanRemarks.length < 10) {

            return res.status(400).json({
                success: false,
                message:
                    'Laboratory remarks must contain at least 10 characters.'
            });
        }

        if (cleanRemarks.length > 2000) {

            return res.status(400).json({
                success: false,
                message:
                    'Laboratory remarks must not exceed 2000 characters.'
            });
        }

        // Verify laboratory.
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

        // Verify product.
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

        // Retrieve original stored PDF.
        const labReport = await LabReport.findOne({
            productID: productId,
            laboratoryID: laboratory.laboratoryID
        }).sort({ uploadedAt: -1 });

        if (!labReport) {

            return res.status(400).json({
                success: false,
                message:
                    'Please upload the laboratory PDF report before verification.'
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

        if (labReport.coverCreatedAt) {

            return res.status(409).json({
                success: false,
                message:
                    'Please upload your original PDF again. ' +
                    'This pending report uses the previous cover format.'
            });
        }

        // Verify original PDF integrity.
        if (
            hash(labReport.fileData) !==
            labReport.fileHash
        ) {
            return res.status(409).json({
                success: false,
                message:
                    'Stored report integrity check failed. ' +
                    'Verification was not submitted.'
            });
        }

        // Independently re-extract and evaluate stored PDF.
        let reportEvaluation;

        try {

            reportEvaluation =
                await evaluateLaboratoryReport(
                    labReport.fileData,
                    product._id.toString()
                );

        } catch (extractionError) {

            console.error(
                'FINAL PDF EVALUATION FAILED:',
                extractionError.message
            );

            return res.status(422).json({
                success: false,
                verificationBlocked: true,
                message:
                    'Verification blocked: ' +
                    extractionError.message
            });
        }

        // Backend-generated decision.
        const cleanDecision =
            reportEvaluation.certificationDecision;

        const cleanTestResult =
            reportEvaluation.testResult;

        // Store all failed entries in the existing failureReasons field.
        const cleanFailureReasons =
            reportEvaluation.failedTests.map(item => ({
                testName: item.testName,
                reason:
                    `${item.section}: ${item.status}`
            }));

        const certificationDate = new Date();

        // =================================================
        // RECORD VERIFICATION ON HYPERLEDGER FABRIC
        // =================================================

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
                    'Fabric transaction was not committed successfully: ' +
                    blockchainHash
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

        // =================================================
        // UPDATE MONGODB AFTER FABRIC COMMIT
        // =================================================

        product.laboratoryID =
            laboratory.laboratoryID;

        product.laboratoryName =
            laboratory.fullName;

        product.testResult =
            cleanTestResult;

        product.labRemarks =
            cleanRemarks;

        product.failureReasons =
            cleanDecision === 'Rejected'
                ? cleanFailureReasons
                : [];

        product.organicStatus =
            cleanDecision;

        product.certificationDate =
            certificationDate;

        product.blockchainHash =
            committedTransactionID;

        await product.save();

        // =================================================
        // SUCCESS RESPONSE
        // =================================================

        return res.status(200).json({
            success: true,
            message:
                'Product verification submitted successfully.',
            data: {
                product,

                certificationDecision:
                    reportEvaluation.certificationDecision,

                testResult:
                    reportEvaluation.testResult,

                laboratoryTests:
                    reportEvaluation.laboratoryTests,

                complianceChecks:
                    reportEvaluation.complianceChecks,

                failedTests:
                    reportEvaluation.failedTests,

                rejectionMessage:
                    reportEvaluation.rejectionMessage
            },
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

        if (
            hash(labReport.fileData) !==
            labReport.fileHash
        ) {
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
