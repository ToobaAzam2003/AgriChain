'use strict';

console.log("producerController loaded");

const bcrypt = require('bcryptjs');
const Producer = require('../models/Producer');
const { getContract } = require('../gateway/fabricGateway');

// =====================================================
// REGISTER PRODUCER
// =====================================================

exports.registerProducer = async (req, res) => {

    let gateway;

    try {

        const {
            fullName,
            email,
            password,
            farmLicenseNumber,
            farmLocation,
            contactNumber
        } = req.body;

        // =====================================================
        // Validation
        // =====================================================

        if (
            !fullName ||
            !email ||
            !password ||
            !farmLicenseNumber ||
            !farmLocation ||
            !contactNumber
        ) {
            return res.status(400).json({
                success: false,
                message: "All fields are required."
            });
        }

        // =====================================================
        // Check existing email
        // =====================================================

        const existingUser = await Producer.findOne({ email });

        if (existingUser) {
            return res.status(400).json({
                success: false,
                message: "Email already registered."
            });
        }

        // =====================================================
        // Hash password
        // =====================================================

        const passwordHash = await bcrypt.hash(password, 10);

        // =====================================================
        // Save login information in MongoDB
        // =====================================================

        const newProducer = new Producer({
            fullName,
            email,
            passwordHash,
            farmLicenseNumber,
            farmLocation,
            contactNumber,
            approvalStatus: "Pending"
        });

        await newProducer.save();

        // =====================================================
        // MongoDB _id becomes Blockchain ProducerID
        // =====================================================

        const producerID = newProducer._id.toString();

        try {

            const connection = await getContract();

            gateway = connection.gateway;
            const contract = connection.contract;

            // =====================================================
            // Store ONLY producer details on blockchain
            // =====================================================

            await contract.submitTransaction(
                "RegisterProducer",
                producerID,
                fullName,
                farmLicenseNumber,
                farmLocation,
                contactNumber
            );

        } catch (fabricError) {

            // Rollback MongoDB if blockchain transaction fails
            await Producer.findByIdAndDelete(newProducer._id);

            throw fabricError;
        }

        // =====================================================
        // Success
        // =====================================================

        return res.status(201).json({
            success: true,
            message: "Registration submitted successfully. Waiting for admin approval.",
            data: {
                id: producerID,
                fullName,
                email,
                approvalStatus: "Pending"
            }
        });

    } catch (err) {

        console.error("Producer Registration Error:", err);

        return res.status(500).json({
            success: false,
            message: err.message
        });

    } finally {

        if (gateway) {
            gateway.close();
        }

    }

};

// =====================================================
// LOGIN PRODUCER
// =====================================================

exports.loginProducer = async (req, res) => {

    try {

        const { email, password } = req.body;

        if (!email || !password) {
            return res.status(400).json({
                success: false,
                message: "Email and password are required."
            });
        }

        // =====================================================
        // Find producer
        // =====================================================

        const producer = await Producer.findOne({ email });

        if (!producer) {
            return res.status(401).json({
                success: false,
                message: "Invalid email or password."
            });
        }

        // =====================================================
        // Verify password
        // =====================================================

        const passwordMatched = await bcrypt.compare(
            password,
            producer.passwordHash
        );

        if (!passwordMatched) {
            return res.status(401).json({
                success: false,
                message: "Invalid email or password."
            });
        }

        // =====================================================
        // Check approval status
        // =====================================================

        if (producer.approvalStatus === "Pending") {
            return res.status(403).json({
                success: false,
                message: "Your account is waiting for admin approval."
            });
        }

        if (producer.approvalStatus === "Rejected") {
            return res.status(403).json({
                success: false,
                message: "Your registration has been rejected."
            });
        }

        // =====================================================
        // Login Success
        // =====================================================

        return res.status(200).json({
            success: true,
            message: "Login successful.",
            data: {
                producerID: producer._id.toString(),
                fullName: producer.fullName,
                email: producer.email,
                farmLicenseNumber: producer.farmLicenseNumber,
                farmLocation: producer.farmLocation,
                contactNumber: producer.contactNumber,
                approvalStatus: producer.approvalStatus,
                role: "Producer"
            }
        });

    } catch (err) {

        console.error("Producer Login Error:", err);

        return res.status(500).json({
            success: false,
            message: err.message
        });

    }

};