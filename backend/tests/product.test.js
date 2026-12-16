
'use strict';

jest.mock('../models/Product', () => jest.fn());

jest.mock('../models/Producer', () => ({
    findById: jest.fn()
}));

jest.mock('../models/Laboratory', () => ({
    findOne: jest.fn()
}));

const Product = require('../models/Product');
const Producer = require('../models/Producer');
const Laboratory = require('../models/Laboratory');

const {
    registerProduct
} = require('../controllers/productController');

describe('Product Registration', () => {

    let req;
    let res;
    let saveMock;

    const producerData = {
        _id: 'producer123',
        fullName: 'Ali Khan',
        farmLocation: 'Abbottabad',
        approvalStatus: 'Approved'
    };

    const laboratoryData = {
        laboratoryID: 'LAB001',
        fullName: 'ABC Testing Laboratory',
        approvalStatus: 'Approved'
    };

    beforeEach(() => {

        jest.clearAllMocks();

        req = {
            body: {
                productName: 'Organic Honey',
                category: 'Honey',
                producerID: 'producer123',
                laboratoryID: 'LAB001',
                harvestDate: '2026-12-10',
                description: 'Pure organic honey'
            }
        };

        res = {
            status: jest.fn().mockReturnThis(),
            json: jest.fn().mockReturnThis()
        };

        Producer.findById.mockResolvedValue(producerData);

        Laboratory.findOne.mockResolvedValue(laboratoryData);

        Product.mockImplementation(function (data) {

            Object.assign(this, data);

            this._id = {
                toString: () => 'product123'
            };

            this.save = jest.fn().mockResolvedValue(undefined);

            saveMock = this.save;
        });

    });

    // 1. Successful registration

    test('should register a product successfully', async () => {

        await registerProduct(req, res);

        expect(Product).toHaveBeenCalled();

        expect(saveMock).toHaveBeenCalled();

        expect(res.status).toHaveBeenCalledWith(201);

        expect(res.json).toHaveBeenCalledWith(
            expect.objectContaining({
                success: true,
                data: expect.objectContaining({
                    productID: 'product123',
                    productName: 'Organic Honey',
                    organicStatus: 'Pending'
                })
            })
        );

    });

    // 2. Missing required fields

    test('should reject registration when required fields are missing', async () => {

        req.body.productName = '';

        await registerProduct(req, res);

        expect(res.status).toHaveBeenCalledWith(400);

        expect(res.json).toHaveBeenCalledWith({
            success: false,
            message: 'All required fields are missing.'
        });

        expect(Producer.findById).not.toHaveBeenCalled();

    });

    // 3. Producer does not exist

    test('should reject registration when producer does not exist', async () => {

        Producer.findById.mockResolvedValue(null);

        await registerProduct(req, res);

        expect(res.status).toHaveBeenCalledWith(404);

        expect(res.json).toHaveBeenCalledWith({
            success: false,
            message: 'Producer not found.'
        });

    });

    // 4. Producer pending approval

    test('should reject registration when producer is pending approval', async () => {

        Producer.findById.mockResolvedValue({
            ...producerData,
            approvalStatus: 'Pending'
        });

        await registerProduct(req, res);

        expect(res.status).toHaveBeenCalledWith(403);

        expect(res.json).toHaveBeenCalledWith({
            success: false,
            message: 'Producer is not approved.'
        });

    });

    // 5. Producer rejected

    test('should reject registration when producer registration is rejected', async () => {

        Producer.findById.mockResolvedValue({
            ...producerData,
            approvalStatus: 'Rejected'
        });

        await registerProduct(req, res);

        expect(res.status).toHaveBeenCalledWith(403);

        expect(res.json).toHaveBeenCalledWith({
            success: false,
            message: 'Producer is not approved.'
        });

    });

    // 6. Laboratory does not exist

    test('should reject registration when selected laboratory does not exist', async () => {

        Laboratory.findOne.mockResolvedValue(null);

        await registerProduct(req, res);

        expect(Laboratory.findOne).toHaveBeenCalledWith({
            laboratoryID: 'LAB001'
        });

        expect(res.status).toHaveBeenCalledWith(404);

        expect(res.json).toHaveBeenCalledWith({
            success: false,
            message: 'Selected laboratory not found.'
        });

    });

    // 7. Laboratory pending approval

    test('should reject registration when laboratory is pending approval', async () => {

        Laboratory.findOne.mockResolvedValue({
            ...laboratoryData,
            approvalStatus: 'Pending'
        });

        await registerProduct(req, res);

        expect(res.status).toHaveBeenCalledWith(403);

        expect(res.json).toHaveBeenCalledWith({
            success: false,
            message: 'Selected laboratory is not approved.'
        });

    });

    // 8. Laboratory rejected

    test('should reject registration when laboratory is rejected', async () => {

        Laboratory.findOne.mockResolvedValue({
            ...laboratoryData,
            approvalStatus: 'Rejected'
        });

        await registerProduct(req, res);

        expect(res.status).toHaveBeenCalledWith(403);

        expect(res.json).toHaveBeenCalledWith({
            success: false,
            message: 'Selected laboratory is not approved.'
        });

    });

    // 9. Product save failure

test('should return server error when product cannot be saved', async () => {

    Product.mockImplementationOnce(function (data) {

        Object.assign(this, data);

        this._id = {
            toString: () => 'product123'
        };

        this.save = jest.fn().mockRejectedValue(
            new Error('Database save failed')
        );

    });

    const consoleSpy = jest.spyOn(
        console,
        'error'
    ).mockImplementation(() => {});

    await registerProduct(req, res);

    expect(res.status).toHaveBeenCalledWith(500);

    expect(res.json).toHaveBeenCalledWith({
        success: false,
        message: 'Database save failed'
    });

    consoleSpy.mockRestore();

});


    // 10. Optional description

    test('should register a product when optional description is omitted', async () => {

        delete req.body.description;

        await registerProduct(req, res);

        expect(res.status).toHaveBeenCalledWith(201);

        expect(saveMock).toHaveBeenCalled();

        expect(Product).toHaveBeenCalledWith(
            expect.objectContaining({
                productName: 'Organic Honey',
                organicStatus: 'Pending'
            })
        );

    });

});
