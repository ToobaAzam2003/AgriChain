'use strict';

console.log("productController loaded");

const Product = require('../models/Product');
const Producer = require('../models/Producer');
const { getContract } = require('../gateway/fabricGateway');

// =====================================================
// REGISTER PRODUCT
// =====================================================

exports.registerProduct = async (req, res) => {
    console.log("Incoming Body:", req.body);

    let gateway;

    try {

        const {
            productName,
            category,
            producerID,
            harvestDate,
            description
        } = req.body;

        // =====================================================
        // Validation
        // =====================================================

        if (
            !productName ||
            !category ||
            !producerID ||
            !harvestDate
        ) {
            return res.status(400).json({
                success: false,
                message: "All required fields are missing."
            });
        }

        // =====================================================
        // Verify Producer Exists
        // =====================================================

        const producer = await Producer.findById(producerID);

        if (!producer) {
            return res.status(404).json({
                success: false,
                message: "Producer not found."
            });
        }

        if (producer.approvalStatus !== "Approved") {
            return res.status(403).json({
                success: false,
                message: "Producer is not approved."
            });
        }

        // =====================================================
        // Save Product in MongoDB
        // =====================================================

        const newProduct = new Product({

            productName,
            category,

            producerID: producer._id.toString(),

            producerName: producer.fullName,

            farmLocation: producer.farmLocation,

            harvestDate,

            description,

            organicStatus: "Pending"

        });

        await newProduct.save();

        // =====================================================
        // MongoDB _id becomes Blockchain ProductID
        // =====================================================

        const productID = newProduct._id.toString();

        try {

            const connection = await getContract();

            gateway = connection.gateway;

            const contract = connection.contract;

            // =====================================================
            // Store Product on Blockchain
            // =====================================================

            await contract.submitTransaction(

                "RegisterProduct",

                productID,
                productName,
                category,
                producer._id.toString(),
                producer.farmLocation,
                harvestDate

            );

        }
        catch (fabricError) {

            // Rollback MongoDB

            await Product.findByIdAndDelete(newProduct._id);

            throw fabricError;
        }

        // =====================================================
        // Success
        // =====================================================

        return res.status(201).json({

            success: true,

            message: "Product registered successfully.",

            data: {

                productID,

                productName,

                producerID: producer._id.toString(),

                producerName: producer.fullName,

                organicStatus: "Pending"

            }

        });

    }
    catch (err) {

        console.error(err);

        return res.status(500).json({

            success: false,

            message: err.message

        });

    }
    finally {

        if (gateway) {
            gateway.close();
        }

    }

};

// =====================================================
// REQUEST LAB VERIFICATION
// =====================================================

exports.requestVerification = async (req, res) => {

    try {

        const product = await Product.findById(req.params.id);

        if (!product) {

            return res.status(404).json({

                success: false,

                message: "Product not found."

            });

        }

        product.organicStatus = "Verification Requested";

        await product.save();

        return res.status(200).json({

            success: true,

            message: "Verification request sent successfully.",

            data: product

        });

    }
    catch (err) {

        return res.status(500).json({

            success: false,

            message: err.message

        });

    }

};

// =====================================================
// GET ALL PRODUCTS
// =====================================================

exports.getProducts = async (req, res) => {

    try {

        const products = await Product.find();

        return res.status(200).json({

            success: true,

            data: products

        });

    }
    catch (err) {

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

        const product = await Product.findById(req.params.id);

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

        return res.status(500).json({

            success: false,

            message: err.message

        });

    }

};

// =====================================================
// DELETE PRODUCT (Temporary)
// =====================================================

exports.deleteProduct = async (req, res) => {

    let gateway;

    try {

        const product = await Product.findById(req.params.id);

        if (!product) {

            return res.status(404).json({

                success: false,

                message: "Product not found."

            });

        }

        const connection = await getContract();

        gateway = connection.gateway;

        const contract = connection.contract;

        await contract.submitTransaction(

            "DeleteProduct",

            product._id.toString()

        );

        await Product.findByIdAndDelete(product._id);

        return res.status(200).json({

            success: true,

            message: "Product deleted successfully."

        });

    }
    catch (err) {

        return res.status(500).json({

            success: false,

            message: err.message

        });

    }
    finally {

        if (gateway) {
            gateway.close();
        }

    }

};