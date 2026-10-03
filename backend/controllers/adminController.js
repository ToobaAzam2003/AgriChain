'use strict';

const Producer = require('../models/Producer');
const Laboratory = require('../models/Laboratory');
const Product = require('../models/Product');

const {
    getOrg2Contract
} = require('../gateway/fabricGatewayOrg2');

const { getContract } = require('../gateway/fabricGateway');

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
// GET ALL LABORATORIES
// ======================================================

exports.getAllLaboratories = async (req, res) => {
    try {
        const laboratories = await Laboratory.find()
            .select('-passwordHash')
            .sort({ createdAt: -1 });

        return res.status(200).json({
            success: true,
            message: 'Laboratories fetched successfully.',
            data: laboratories
        });
    } catch (err) {
        console.error(
            'Get Laboratories Error:',
            err
        );

        return res.status(500).json({
            success: false,
            message: err.message
        });
    }
};

// ======================================================
// GET ALL PRODUCERS
// ======================================================

exports.getAllProducers = async (req, res) => {
    try {
        const producers = await Producer.find()
            .select('-passwordHash')
            .sort({ createdAt: -1 });

        return res.status(200).json({
            success: true,
            message: 'Producers fetched successfully.',
            data: producers
        });
    } catch (err) {
        console.error(
            'Get Producers Error:',
            err
        );

        return res.status(500).json({
            success: false,
            message: err.message
        });
    }
};

// ======================================================
// GET ALL PRODUCTS
// ======================================================

exports.getAllProducts = async (req, res) => {
    try {
        const products = await Product.find()
            .sort({ createdAt: -1 });

        return res.status(200).json({
            success: true,
            message: 'Products fetched successfully.',
            data: products
        });
    } catch (err) {
        console.error(
            'Get Products Error:',
            err
        );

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

    let gateway;

    try {

        // =====================================================
        // Find producer in MongoDB
        // =====================================================

        const producer = await Producer.findById(req.params.id);

        if (!producer) {
            return res.status(404).json({
                success: false,
                message: "Producer not found."
            });
        }

        // =====================================================
        // Check if already approved
        // =====================================================

        if (producer.approvalStatus === "Approved") {
            return res.status(400).json({
                success: false,
                message: "Producer is already approved."
            });
        }

        // =====================================================
        // Connect to Org1 Fabric
        // =====================================================

        const connection = await getContract();

        gateway = connection.gateway;
        const contract = connection.contract;

        // =====================================================
        // Check whether producer already exists on Fabric
        // =====================================================

        let producerExists = false;

        try {

            await contract.evaluateTransaction(
                "ReadProducer",
                producer._id.toString()
            );

            producerExists = true;

        } catch (error) {

            producerExists = false;
        }

        // =====================================================
        // Register producer on Fabric
        // =====================================================

        if (!producerExists) {

            await contract.submitTransaction(
                "RegisterProducer",
                producer._id.toString(),
                producer.fullName,
                producer.farmLicenseNumber,
                producer.farmLocation,
                producer.contactNumber
            );

            console.log(
                `Producer ${producer._id} registered on Fabric.`
            );

        } else {

            console.log(
                `Producer ${producer._id} already exists on Fabric.`
            );
        }

        // =====================================================
        // Update MongoDB ONLY after Fabric succeeds
        // =====================================================

        producer.approvalStatus = "Approved";

        await producer.save();

        // =====================================================
        // Success
        // =====================================================

        return res.status(200).json({
            success: true,
            message: "Producer approved and registered on blockchain successfully.",
            data: producer
        });

    } catch (err) {

        console.error("Approve Producer Error:", err);

        return res.status(500).json({
            success: false,
            message: "Producer approval failed. MongoDB approval status was not changed.",
            error: err.message
        });

    } finally {

        if (gateway) {
            gateway.close();
        }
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

    let gateway;

    try {

        // --------------------------------------------------
        // 1. Find laboratory in MongoDB
        // --------------------------------------------------

        const laboratory = await Laboratory.findById(
            req.params.id
        );

        if (!laboratory) {
            return res.status(404).json({
                success: false,
                message: "Laboratory not found."
            });
        }

        // --------------------------------------------------
        // 2. Prevent approving an already approved lab
        // --------------------------------------------------

        if (laboratory.approvalStatus === "Approved") {
            return res.status(400).json({
                success: false,
                message: "Laboratory is already approved."
            });
        }

        // --------------------------------------------------
        // 3. Connect to Org2 Fabric
        // --------------------------------------------------

        const result = await getOrg2Contract();

        gateway = result.gateway;
        const contract = result.contract;

        // --------------------------------------------------
        // 4. Check whether laboratory already exists on
        //    the Fabric ledger
        // --------------------------------------------------

        let laboratoryExists = false;

        try {

            await contract.evaluateTransaction(
                'ReadLaboratory',
                laboratory.laboratoryID
            );

            laboratoryExists = true;

        } catch (error) {

            // ReadLaboratory throws an error when the record
            // does not exist. That is expected here.
            laboratoryExists = false;
        }

        // --------------------------------------------------
        // 5. Register laboratory on Fabric if needed
        // --------------------------------------------------

        if (!laboratoryExists) {

            await contract.submitTransaction(
                'RegisterLaboratory',
                laboratory.laboratoryID,
                laboratory.fullName,
                laboratory.labAccreditationNumber,
                laboratory.labLocation,
                laboratory.contactNumber
            );

            console.log(
                `Laboratory ${laboratory.laboratoryID} registered on Fabric.`
            );

        } else {

            console.log(
                `Laboratory ${laboratory.laboratoryID} already exists on Fabric.`
            );
        }

        // --------------------------------------------------
        // 6. Only mark MongoDB as Approved after Fabric
        //    registration succeeds
        // --------------------------------------------------

        laboratory.approvalStatus = "Approved";

        await laboratory.save();

        // --------------------------------------------------
        // 7. Send successful response
        // --------------------------------------------------

        return res.status(200).json({
            success: true,
            message: "Laboratory approved and registered on blockchain successfully.",
            data: laboratory
        });

    } catch (err) {

        console.error(
            "Approve Laboratory Error:",
            err
        );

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