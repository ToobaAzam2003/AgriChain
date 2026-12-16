'use strict';

jest.mock('../models/Laboratory', () => ({
    findOne: jest.fn()
}));

jest.mock('../models/Product', () => ({
    findById: jest.fn()
}));

jest.mock('../models/LabReport', () => {
    const MockLabReport = jest.fn();

    MockLabReport.deleteMany = jest.fn();

    return MockLabReport;
});

jest.mock('../gateway/fabricGatewayOrg2', () => ({
    getOrg2Contract: jest.fn()
}));

const crypto = require('crypto');
const { PDFDocument } = require('pdf-lib');

const Laboratory = require('../models/Laboratory');
const Product = require('../models/Product');
const LabReport = require('../models/LabReport');

const {
    uploadLabReport
} = require('../controllers/laboratoryController');

describe('Laboratory Report Upload', () => {

    let req;
    let res;
    let pdfBuffer;
    let saveMock;

    const productId = '507f1f77bcf86cd799439011';

    const laboratoryData = {
        laboratoryID: 'LAB001',
        approvalStatus: 'Approved'
    };

    const productData = {
        _id: productId,
        producerID: 'PROD001',
        laboratoryID: 'LAB001',
        organicStatus: 'Verification Requested'
    };

    beforeEach(async () => {

        jest.clearAllMocks();

        // Generate a valid one-page PDF.

        const pdf = await PDFDocument.create();

        pdf.addPage();

        pdfBuffer = Buffer.from(
            await pdf.save()
        );

        req = {
            params: {
                productId
            },

            body: {
                laboratoryID: 'LAB001'
            },

            file: {
                originalname: 'lab-report.pdf',
                mimetype: 'application/pdf',
                buffer: pdfBuffer
            }
        };

        res = {
            status: jest.fn().mockReturnThis(),
            json: jest.fn().mockReturnThis()
        };

        Laboratory.findOne.mockResolvedValue(
            laboratoryData
        );

        Product.findById.mockResolvedValue(
            productData
        );

        LabReport.deleteMany.mockResolvedValue({
            deletedCount: 0
        });

        LabReport.mockImplementation(function (data) {

            Object.assign(this, data);

            this._id = {
                toString: () => 'report123'
            };

            this.uploadedAt = new Date(
                '2026-12-15T10:00:00Z'
            );

            this.save = jest.fn().mockResolvedValue(
                undefined
            );

            saveMock = this.save;

        });

    });

    // 1. Successful PDF upload

    test('should upload a valid PDF report successfully', async () => {

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(201);

        expect(LabReport.deleteMany).toHaveBeenCalledWith({
            productID: productId,
            laboratoryID: 'LAB001'
        });

        expect(saveMock).toHaveBeenCalled();

        expect(res.json).toHaveBeenCalledWith(
            expect.objectContaining({
                success: true,
                data: expect.objectContaining({
                    reportID: 'report123',
                    productID: productId,
                    producerID: 'PROD001',
                    laboratoryID: 'LAB001',
                    fileName: 'lab-report.pdf',
                    contentType: 'application/pdf'
                })
            })
        );

    });

    // 2. Invalid product ID

    test('should reject an invalid product ID', async () => {

        req.params.productId = 'invalid-id';

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(400);

        expect(Product.findById).not.toHaveBeenCalled();

    });

    // 3. Missing laboratory ID

    test('should reject upload when laboratory ID is missing', async () => {

        req.body.laboratoryID = '';

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(400);

        expect(Laboratory.findOne).not.toHaveBeenCalled();

    });

    // 4. Missing uploaded file

    test('should reject upload when no PDF file is provided', async () => {

        req.file = undefined;

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(400);

        expect(LabReport).not.toHaveBeenCalled();

    });

    // 5. Empty uploaded file

    test('should reject an empty uploaded file', async () => {

        req.file.buffer = Buffer.alloc(0);

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(400);

    });

    // 6. Laboratory not found

    test('should reject upload when laboratory does not exist', async () => {

        Laboratory.findOne.mockResolvedValue(null);

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(404);

    });

    // 7. Laboratory not approved

    test('should reject upload from an unapproved laboratory', async () => {

        Laboratory.findOne.mockResolvedValue({
            ...laboratoryData,
            approvalStatus: 'Pending'
        });

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(403);

    });

    // 8. Product not found

    test('should reject upload when product does not exist', async () => {

        Product.findById.mockResolvedValue(null);

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(404);

    });

    // 9. Product assigned to another laboratory

    test('should reject upload when product belongs to another laboratory', async () => {

        Product.findById.mockResolvedValue({
            ...productData,
            laboratoryID: 'LAB002'
        });

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(403);

    });

    // 10. Product not awaiting verification

    test('should reject upload when product is not awaiting verification', async () => {

        Product.findById.mockResolvedValue({
            ...productData,
            organicStatus: 'Pending'
        });

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(400);

    });

    // 11. Invalid or corrupted PDF

    test('should reject an unreadable PDF file', async () => {

        req.file.buffer = Buffer.from(
            'This is not a valid PDF document.'
        );

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(400);

        expect(LabReport).not.toHaveBeenCalled();

    });

// 12. PDF with no pages

test('should reject a PDF containing no pages', async () => {

    const emptyPDF = await PDFDocument.create();

    req.file.buffer = Buffer.from(
        await emptyPDF.save({
            addDefaultPage: false
        })
    );

    await uploadLabReport(req, res);

    expect(res.status).toHaveBeenCalledWith(400);

    expect(LabReport).not.toHaveBeenCalled();

});

    // 13. Verify SHA-256 hash

    test('should calculate the correct SHA-256 hash of the uploaded PDF', async () => {

        const expectedHash = crypto
            .createHash('sha256')
            .update(pdfBuffer)
            .digest('hex');

        await uploadLabReport(req, res);

        expect(LabReport).toHaveBeenCalledWith(
            expect.objectContaining({
                fileHash: expectedHash
            })
        );

        expect(res.json).toHaveBeenCalledWith(
            expect.objectContaining({
                data: expect.objectContaining({
                    fileHash: expectedHash
                })
            })
        );

    });

    // 14. Preserve original PDF bytes

    test('should store the original PDF bytes without modification', async () => {

        await uploadLabReport(req, res);

        expect(LabReport).toHaveBeenCalledWith(
            expect.objectContaining({
                fileData: pdfBuffer
            })
        );

        const savedReport = LabReport.mock.instances[0];

        expect(
            Buffer.compare(savedReport.fileData, pdfBuffer)
        ).toBe(0);

    });

    // 15. Database save failure

    test('should return server error when report cannot be saved', async () => {

        LabReport.mockImplementationOnce(function (data) {

            Object.assign(this, data);

            this._id = {
                toString: () => 'report123'
            };

            this.uploadedAt = new Date();

            this.save = jest.fn().mockRejectedValue(
                new Error('Database save failed')
            );

        });

        const consoleSpy = jest.spyOn(
            console,
            'error'
        ).mockImplementation(() => {});

        await uploadLabReport(req, res);

        expect(res.status).toHaveBeenCalledWith(500);

        expect(res.json).toHaveBeenCalledWith({
            success: false,
            message: 'Database save failed'
        });

        consoleSpy.mockRestore();

    });

});
