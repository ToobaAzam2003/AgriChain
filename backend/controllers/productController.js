'use strict';

console.log("productController loaded");

const Product = require('../models/Product');
const Producer = require('../models/Producer');
const Laboratory = require('../models/Laboratory');

//const { getContract } = require('../gateway/fabricGateway');

// =====================================================
// REGISTER PRODUCT
// =====================================================

exports.registerProduct = async (req, res) => {

    console.log("Incoming Body:", req.body);

    try {

        const {
            productName,
            category,
            producerID,
            laboratoryID,
            harvestDate,
            description
        } = req.body;

        // =====================================================
        // VALIDATION
        // =====================================================

        if (
            !productName ||
            !category ||
            !producerID ||
            !laboratoryID ||
            !harvestDate
        ) {

            return res.status(400).json({
                success: false,
                message: "All required fields are missing."
            });

        }

        // =====================================================
        // VERIFY PRODUCER EXISTS
        // =====================================================

        const producer =
            await Producer.findById(producerID);

        if (!producer) {

            return res.status(404).json({
                success: false,
                message: "Producer not found."
            });

        }

        // =====================================================
        // VERIFY PRODUCER IS APPROVED
        // =====================================================

        if (producer.approvalStatus !== "Approved") {

            return res.status(403).json({
                success: false,
                message: "Producer is not approved."
            });

        }

        // =====================================================
        // VERIFY LABORATORY EXISTS
        // =====================================================

        const laboratory =
            await Laboratory.findOne({
                laboratoryID: laboratoryID.toString().trim()
            });

        if (!laboratory) {

            return res.status(404).json({
                success: false,
                message: "Selected laboratory not found."
            });

        }

        // =====================================================
        // VERIFY LABORATORY IS APPROVED
        // =====================================================

        if (laboratory.approvalStatus !== "Approved") {

            return res.status(403).json({
                success: false,
                message:
                    "Selected laboratory is not approved."
            });

        }

        // =====================================================
        // SAVE PRODUCT IN MONGODB
        // =====================================================
        //
        // Product is NOT stored on Fabric at registration.
        //
        // Flow:
        //
        // Producer registers product
        //        ↓
        // MongoDB = Pending
        //        ↓
        // Producer requests verification
        //        ↓
        // Assigned laboratory verifies
        //        ↓
        // Certified / Rejected
        //        ↓
        // Record verification on Fabric
        //
        // =====================================================

        const newProduct = new Product({

            productName,

            category,

            producerID:
                producer._id.toString(),

            producerName:
                producer.fullName,

            farmLocation:
                producer.farmLocation,

            harvestDate,

            description,

            // ---------------------------------------------
            // SELECTED LABORATORY
            // ---------------------------------------------

            laboratoryID:
                laboratory.laboratoryID,

            laboratoryName:
                laboratory.fullName,

            // ---------------------------------------------
            // INITIAL STATUS
            // ---------------------------------------------

            organicStatus:
                "Pending"

        });

        await newProduct.save();

        // =====================================================
        // PRODUCT ID
        // =====================================================

        const productID =
            newProduct._id.toString();

        // =====================================================
        // SUCCESS RESPONSE
        // =====================================================

        return res.status(201).json({

            success: true,

            message:
                "Product registered successfully. Waiting for laboratory verification.",

            data: {

                productID,

                productName,

                category,

                producerID:
                    producer._id.toString(),

                producerName:
                    producer.fullName,

                farmLocation:
                    producer.farmLocation,

                laboratoryID:
                    laboratory.laboratoryID,

                laboratoryName:
                    laboratory.fullName,

                harvestDate,

                description,

                organicStatus:
                    "Pending"

            }

        });

    }
    catch (err) {

        console.error(
            "Register Product Error:",
            err
        );

        return res.status(500).json({

            success: false,

            message: err.message

        });

    }

};


// =====================================================
// REQUEST LABORATORY VERIFICATION
// =====================================================

exports.requestVerification = async (req, res) => {

    try {

        const { productId } = req.params;

        // =====================================================
        // FIND PRODUCT
        // =====================================================

        const product =
            await Product.findById(productId);

        if (!product) {

            return res.status(404).json({

                success: false,

                message: "Product not found."

            });

        }

        // =====================================================
        // CHECK CURRENT STATUS
        // =====================================================

        if (product.organicStatus !== "Pending") {

            return res.status(400).json({

                success: false,

                message:
                    `Product cannot request verification because its current status is ${product.organicStatus}.`

            });

        }

        // =====================================================
        // CHECK LABORATORY ASSIGNMENT
        // =====================================================

        if (
            !product.laboratoryID ||
            product.laboratoryID.trim() === ""
        ) {

            return res.status(400).json({

                success: false,

                message:
                    "No laboratory has been assigned to this product."

            });

        }

        // =====================================================
        // VERIFY ASSIGNED LABORATORY STILL EXISTS
        // =====================================================

        const laboratory =
            await Laboratory.findOne({
                laboratoryID:
                    product.laboratoryID
            });

        if (!laboratory) {

            return res.status(404).json({

                success: false,

                message:
                    "The assigned laboratory could not be found."

            });

        }

        // =====================================================
        // VERIFY LABORATORY IS STILL APPROVED
        // =====================================================

        if (laboratory.approvalStatus !== "Approved") {

            return res.status(403).json({

                success: false,

                message:
                    "The assigned laboratory is no longer approved."

            });

        }

        // =====================================================
        // UPDATE STATUS
        // =====================================================

        product.organicStatus =
            "Verification Requested";

        await product.save();

        // =====================================================
        // SUCCESS
        // =====================================================

        return res.status(200).json({

            success: true,

            message:
                "Laboratory verification requested successfully.",

            data: {

                productID:
                    product._id.toString(),

                productName:
                    product.productName,

                laboratoryID:
                    product.laboratoryID,

                laboratoryName:
                    product.laboratoryName,

                organicStatus:
                    product.organicStatus

            }

        });

    }
    catch (err) {

        console.error(
            "Request Verification Error:",
            err
        );

        return res.status(500).json({

            success: false,

            message: err.message

        });

    }

};


// =====================================================
// GET ALL PRODUCTS
// =====================================================

exports.getAllProducts = async (req, res) => {

    try {

        const products =
            await Product.find().sort({
                createdAt: -1
            });

        return res.status(200).json({

            success: true,

            data: products

        });

    }
    catch (err) {

        console.error(
            "Get All Products Error:",
            err
        );

        return res.status(500).json({

            success: false,

            message: err.message

        });

    }

};


// =====================================================
// GET PRODUCT BY ID
// =====================================================

exports.getProductById = async (req, res) => {

    try {

        const { id } = req.params;

        const product =
            await Product.findById(id);

        if (!product) {

            return res.status(404).json({

                success: false,

                message: "Product not found."

            });

        }

        return res.status(200).json({

            success: true,

            data: product

        });

    }
    catch (err) {

        console.error(
            "Get Product Error:",
            err
        );

        return res.status(500).json({

            success: false,

            message: err.message

        });

    }

};