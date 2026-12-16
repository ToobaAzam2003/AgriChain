'use strict';

const express = require('express');
const request = require('supertest');

jest.mock('bcryptjs', () => ({
    hash: jest.fn(),
    compare: jest.fn()
}));

const bcrypt = require('bcryptjs');

// Mock MongoDB models
jest.mock('../models/Producer', () => {
    const Model = jest.fn(function (data) {
        Object.assign(this, data);
        this._id = {
            toString: () => 'producer-test-id'
        };
        this.save = jest.fn().mockResolvedValue(this);
    });

    Model.findOne = jest.fn();

    return Model;
});

jest.mock('../models/Laboratory', () => {
    const Model = jest.fn(function (data) {
        Object.assign(this, data);
        this.save = jest.fn().mockResolvedValue(this);
    });

    Model.findOne = jest.fn();

    return Model;
});

// Mock unrelated database and Fabric dependencies
jest.mock('../models/Product', () => ({}));
jest.mock('../models/LabReport', () => ({}));

jest.mock('../gateway/fabricGateway', () => ({
    getContract: jest.fn()
}));

jest.mock('../gateway/fabricGatewayOrg2', () => ({
    getOrg2Contract: jest.fn()
}));

// Import models after defining mocks
const Producer = require('../models/Producer');
const Laboratory = require('../models/Laboratory');

// Use the actual application routes without starting the server
const producerRoutes = require('../routes/producerRoutes');
const laboratoryRoutes = require('../routes/laboratoryRoutes');

const app = express();

app.use(express.json());
app.use('/producer', producerRoutes);
app.use('/laboratory', laboratoryRoutes);

beforeEach(() => {
    jest.clearAllMocks();

    Producer.findOne.mockReset();
    Laboratory.findOne.mockReset();

    bcrypt.hash.mockResolvedValue('hashed-password');
});

// =====================================================
// PRODUCER REGISTRATION TESTS
// =====================================================

describe('Producer Registration', () => {

    test('should register a producer successfully', async () => {
        Producer.findOne.mockResolvedValue(null);

        const response = await request(app)
            .post('/producer/register')
            .send({
                fullName: 'Test Producer',
                email: 'producer@example.com',
                password: 'Password123',
                farmLicenseNumber: 'FARM-001',
                farmLocation: 'Abbottabad',
                contactNumber: '03001234567'
            });

        expect(response.status).toBe(201);
        expect(response.body.success).toBe(true);
        expect(response.body.data.approvalStatus).toBe('Pending');

        expect(bcrypt.hash).toHaveBeenCalledWith(
            'Password123',
            10
        );

        expect(Producer).toHaveBeenCalledWith(
            expect.objectContaining({
                approvalStatus: 'Pending',
                passwordHash: 'hashed-password'
            })
        );
    });

    test('should reject registration when required fields are missing', async () => {
        const response = await request(app)
            .post('/producer/register')
            .send({
                fullName: 'Test Producer',
                email: 'producer@example.com'
            });

        expect(response.status).toBe(400);
        expect(response.body.message).toBe(
            'All fields are required.'
        );
    });

    test('should reject an invalid email address', async () => {
        const response = await request(app)
            .post('/producer/register')
            .send({
                fullName: 'Test Producer',
                email: 'invalid-email',
                password: 'Password123',
                farmLicenseNumber: 'FARM-001',
                farmLocation: 'Abbottabad',
                contactNumber: '03001234567'
            });

        expect(response.status).toBe(400);
        expect(response.body.message).toBe(
            'Please enter a valid email address.'
        );
    });

    test('should reject an invalid Pakistani contact number', async () => {
        const response = await request(app)
            .post('/producer/register')
            .send({
                fullName: 'Test Producer',
                email: 'producer@example.com',
                password: 'Password123',
                farmLicenseNumber: 'FARM-001',
                farmLocation: 'Abbottabad',
                contactNumber: '12345'
            });

        expect(response.status).toBe(400);
        expect(response.body.message).toBe(
            'Please enter a valid Pakistani contact number.'
        );
    });

    test('should reject an already registered email', async () => {
        Producer.findOne.mockResolvedValue({
            email: 'producer@example.com'
        });

        const response = await request(app)
            .post('/producer/register')
            .send({
                fullName: 'Test Producer',
                email: 'producer@example.com',
                password: 'Password123',
                farmLicenseNumber: 'FARM-001',
                farmLocation: 'Abbottabad',
                contactNumber: '03001234567'
            });

        expect(response.status).toBe(400);
        expect(response.body.message).toBe(
            'Email already registered.'
        );
    });
});

// =====================================================
// PRODUCER LOGIN TESTS
// =====================================================

describe('Producer Login', () => {

    const producer = {
        _id: {
            toString: () => 'producer-test-id'
        },
        fullName: 'Test Producer',
        email: 'producer@example.com',
        passwordHash: 'hashed-password',
        farmLicenseNumber: 'FARM-001',
        farmLocation: 'Abbottabad',
        contactNumber: '03001234567',
        approvalStatus: 'Approved'
    };

    test('should log in an approved producer successfully', async () => {
        Producer.findOne.mockResolvedValue(producer);
        bcrypt.compare.mockResolvedValue(true);

        const response = await request(app)
            .post('/producer/login')
            .send({
                email: 'producer@example.com',
                password: 'Password123'
            });

        expect(response.status).toBe(200);
        expect(response.body.success).toBe(true);
        expect(response.body.data.role).toBe('Producer');
        expect(response.body.data.approvalStatus).toBe('Approved');
    });

    test('should reject login when credentials are missing', async () => {
        const response = await request(app)
            .post('/producer/login')
            .send({
                email: 'producer@example.com'
            });

        expect(response.status).toBe(400);
        expect(response.body.message).toBe(
            'Email and password are required.'
        );
    });

    test('should reject an unregistered producer', async () => {
        Producer.findOne.mockResolvedValue(null);

        const response = await request(app)
            .post('/producer/login')
            .send({
                email: 'unknown@example.com',
                password: 'Password123'
            });

        expect(response.status).toBe(401);
        expect(response.body.message).toBe(
            'Invalid email or password.'
        );
    });

    test('should reject an incorrect password', async () => {
        Producer.findOne.mockResolvedValue(producer);
        bcrypt.compare.mockResolvedValue(false);

        const response = await request(app)
            .post('/producer/login')
            .send({
                email: 'producer@example.com',
                password: 'WrongPassword'
            });

        expect(response.status).toBe(401);
    });

    test('should reject a producer whose account is pending approval', async () => {
        Producer.findOne.mockResolvedValue({
            ...producer,
            approvalStatus: 'Pending'
        });

        bcrypt.compare.mockResolvedValue(true);

        const response = await request(app)
            .post('/producer/login')
            .send({
                email: 'producer@example.com',
                password: 'Password123'
            });

        expect(response.status).toBe(403);
        expect(response.body.message).toBe(
            'Your account is waiting for admin approval.'
        );
    });

    test('should reject a producer whose registration was rejected', async () => {
        Producer.findOne.mockResolvedValue({
            ...producer,
            approvalStatus: 'Rejected'
        });

        bcrypt.compare.mockResolvedValue(true);

        const response = await request(app)
            .post('/producer/login')
            .send({
                email: 'producer@example.com',
                password: 'Password123'
            });

        expect(response.status).toBe(403);
        expect(response.body.message).toBe(
            'Your registration has been rejected.'
        );
    });
});

// =====================================================
// LABORATORY REGISTRATION TESTS
// =====================================================

describe('Laboratory Registration', () => {

    test('should register a laboratory successfully', async () => {
        Laboratory.findOne.mockResolvedValue(null);

        const response = await request(app)
            .post('/laboratory/register')
            .send({
                fullName: 'Test Laboratory',
                email: 'lab@example.com',
                password: 'Password123',
                labAccreditationNumber: 'LAB-001',
                labLocation: 'Abbottabad',
                contactNumber: '03001234567'
            });

        expect(response.status).toBe(201);
        expect(response.body.success).toBe(true);
        expect(response.body.data.approvalStatus).toBe('Pending');

        expect(bcrypt.hash).toHaveBeenCalledWith(
            'Password123',
            10
        );
    });

    test('should reject laboratory registration when required fields are missing', async () => {
        const response = await request(app)
            .post('/laboratory/register')
            .send({
                fullName: 'Test Laboratory',
                email: 'lab@example.com'
            });

        expect(response.status).toBe(400);
        expect(response.body.message).toBe(
            'All fields are required.'
        );
    });

    test('should reject an already registered laboratory email', async () => {
        Laboratory.findOne.mockResolvedValueOnce({
            email: 'lab@example.com'
        });

        const response = await request(app)
            .post('/laboratory/register')
            .send({
                fullName: 'Test Laboratory',
                email: 'lab@example.com',
                password: 'Password123',
                labAccreditationNumber: 'LAB-001',
                labLocation: 'Abbottabad',
                contactNumber: '03001234567'
            });

        expect(response.status).toBe(400);
        expect(response.body.message).toBe(
            'Email is already registered.'
        );
    });
});

// =====================================================
// LABORATORY LOGIN TESTS
// =====================================================

describe('Laboratory Login', () => {

    const laboratory = {
        laboratoryID: 'lab-test-id',
        fullName: 'Test Laboratory',
        email: 'lab@example.com',
        passwordHash: 'hashed-password',
        labAccreditationNumber: 'LAB-001',
        labLocation: 'Abbottabad',
        contactNumber: '03001234567',
        approvalStatus: 'Approved'
    };

    test('should log in an approved laboratory successfully', async () => {
        Laboratory.findOne.mockResolvedValue(laboratory);
        bcrypt.compare.mockResolvedValue(true);

        const response = await request(app)
            .post('/laboratory/login')
            .send({
                email: 'lab@example.com',
                password: 'Password123'
            });

        expect(response.status).toBe(200);
        expect(response.body.success).toBe(true);
        expect(response.body.data.role).toBe('Laboratory');
        expect(response.body.data.approvalStatus).toBe('Approved');
    });

    test('should reject laboratory login when credentials are missing', async () => {
        const response = await request(app)
            .post('/laboratory/login')
            .send({
                email: 'lab@example.com'
            });

        expect(response.status).toBe(400);
    });

    test('should reject an unregistered laboratory', async () => {
        Laboratory.findOne.mockResolvedValue(null);

        const response = await request(app)
            .post('/laboratory/login')
            .send({
                email: 'unknown@example.com',
                password: 'Password123'
            });

        expect(response.status).toBe(401);
    });

    test('should reject an incorrect laboratory password', async () => {
        Laboratory.findOne.mockResolvedValue(laboratory);
        bcrypt.compare.mockResolvedValue(false);

        const response = await request(app)
            .post('/laboratory/login')
            .send({
                email: 'lab@example.com',
                password: 'WrongPassword'
            });

        expect(response.status).toBe(401);
    });

    test('should reject a laboratory whose account is pending approval', async () => {
        Laboratory.findOne.mockResolvedValue({
            ...laboratory,
            approvalStatus: 'Pending'
        });

        bcrypt.compare.mockResolvedValue(true);

        const response = await request(app)
            .post('/laboratory/login')
            .send({
                email: 'lab@example.com',
                password: 'Password123'
            });

        expect(response.status).toBe(403);
    });

    test('should reject a laboratory whose registration was rejected', async () => {
        Laboratory.findOne.mockResolvedValue({
            ...laboratory,
            approvalStatus: 'Rejected'
        });

        bcrypt.compare.mockResolvedValue(true);

        const response = await request(app)
            .post('/laboratory/login')
            .send({
                email: 'lab@example.com',
                password: 'Password123'
            });

        expect(response.status).toBe(403);
    });
});
