'use strict';

const Producer = require('../models/Producer');
const Laboratory = require('../models/Laboratory');

// ======================================================
// ADMIN LOGIN
// ======================================================

exports.loginAdmin = async (req, res) => {

    try {

        const { email, password } = req.body;

        if (
            email === "admin@agrichain.com" &&
            password === "admin123"
        ) {
            return res.status(200).json({
                success: true,
                message: "Admin login successful.",
                data: {
                    fullName: "System Admin",
                    email,
                    role: "Admin"
                }
            });
        }

        return res.status(401).json({
            success: false,
            message: "Invalid admin credentials."
        });

    } catch (err) {

        return res.status(500).json({
            success: false,
            message: err.message
        });

    }

};

// ======================================================
// GET ALL PENDING REQUESTS
// ======================================================

exports.getPendingRequests = async (req, res) => {

    try {

        const pendingProducers = await Producer.find({
            approvalStatus: "Pending"
        });

        const pendingLaboratories = await Laboratory.find({
            approvalStatus: "Pending"
        });

        return res.status(200).json({
            success: true,
            message: "Pending requests fetched successfully.",
            data: {
                producers: pendingProducers,
                laboratories: pendingLaboratories
            }
        });

    } catch (err) {

        return res.status(500).json({
            success: false,
            message: err.message
        });

    }

};

// ======================================================
// APPROVE PRODUCER
// ======================================================

exports.approveProducer = async (req, res) => {

    try {

        const producer = await Producer.findByIdAndUpdate(
            req.params.id,
            {
                approvalStatus: "Approved"
            },
            {
                new: true
            }
        );

        if (!producer) {
            return res.status(404).json({
                success: false,
                message: "Producer not found."
            });
        }

        return res.status(200).json({
            success: true,
            message: "Producer approved successfully.",
            data: producer
        });

    } catch (err) {

        return res.status(500).json({
            success: false,
            message: err.message
        });

    }

};

// ======================================================
// REJECT PRODUCER
// ======================================================

exports.rejectProducer = async (req, res) => {

    try {

        const producer = await Producer.findByIdAndUpdate(
            req.params.id,
            {
                approvalStatus: "Rejected"
            },
            {
                new: true
            }
        );

        if (!producer) {
            return res.status(404).json({
                success: false,
                message: "Producer not found."
            });
        }

        return res.status(200).json({
            success: true,
            message: "Producer rejected successfully.",
            data: producer
        });

    } catch (err) {

        return res.status(500).json({
            success: false,
            message: err.message
        });

    }

};

// ======================================================
// APPROVE LABORATORY
// ======================================================

exports.approveLaboratory = async (req, res) => {

    try {

        const laboratory = await Laboratory.findByIdAndUpdate(
            req.params.id,
            {
                approvalStatus: "Approved"
            },
            {
                new: true
            }
        );

        if (!laboratory) {
            return res.status(404).json({
                success: false,
                message: "Laboratory not found."
            });
        }

        return res.status(200).json({
            success: true,
            message: "Laboratory approved successfully.",
            data: laboratory
        });

    } catch (err) {

        return res.status(500).json({
            success: false,
            message: err.message
        });

    }

};

// ======================================================
// REJECT LABORATORY
// ======================================================

exports.rejectLaboratory = async (req, res) => {

    try {

        const laboratory = await Laboratory.findByIdAndUpdate(
            req.params.id,
            {
                approvalStatus: "Rejected"
            },
            {
                new: true
            }
        );

        if (!laboratory) {
            return res.status(404).json({
                success: false,
                message: "Laboratory not found."
            });
        }

        return res.status(200).json({
            success: true,
            message: "Laboratory rejected successfully.",
            data: laboratory
        });

    } catch (err) {

        return res.status(500).json({
            success: false,
            message: err.message
        });

    }

};