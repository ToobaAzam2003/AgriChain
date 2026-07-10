const Product = require("../models/Product");

exports.registerProduct = async (req, res) => {
  try {
    const {
      productID,
      productName,
      category,
      producerID,
      producerName,
      producerEmail,
      farmLocation,
      harvestDate,
      description,
    } = req.body;

    if (!productID || !productName) {
      return res.status(400).json({
        success: false,
        message: "Product ID and product name are required",
      });
    }

    const existingProduct = await Product.findOne({ productID });

    if (existingProduct) {
      return res.status(400).json({
        success: false,
        message: "Product already exists",
      });
    }

    const product = await Product.create({
      productID,
      productName,
      category,
      producerID,
      producerName,
      producerEmail,
      farmLocation,
      harvestDate,
      description,
      organicStatus: "Pending",
    });

    res.status(201).json({
      success: true,
      message: "Product registered successfully",
      data: product,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.getAllProducts = async (req, res) => {
  try {
    const { producerEmail, status } = req.query;

    const filter = {};

    if (producerEmail) {
      filter.producerEmail = producerEmail;
    }

    if (status) {
      filter.organicStatus = status;
    }

    const products = await Product.find(filter).sort({ createdAt: -1 });

    res.json({
      success: true,
      data: products,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.getProductById = async (req, res) => {
  try {
    const product = await Product.findOne({ productID: req.params.id });

    if (!product) {
      return res.status(404).json({
        success: false,
        message: "Product not found",
      });
    }

    res.json({
      success: true,
      data: product,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.updateProduct = async (req, res) => {
  try {
    const product = await Product.findOneAndUpdate(
      { productID: req.params.id },
      req.body,
      { new: true }
    );

    if (!product) {
      return res.status(404).json({
        success: false,
        message: "Product not found",
      });
    }

    res.json({
      success: true,
      message: "Product updated successfully",
      data: product,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.deleteProduct = async (req, res) => {
  try {
    const product = await Product.findOneAndDelete({
      productID: req.params.id,
    });

    if (!product) {
      return res.status(404).json({
        success: false,
        message: "Product not found",
      });
    }

    res.json({
      success: true,
      message: "Product deleted successfully",
      data: product,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.traceProduct = async (req, res) => {
  try {
    const product = await Product.findOne({ productID: req.params.id });

    if (!product) {
      return res.status(404).json({
        success: false,
        message: "Product not found",
      });
    }

    res.json({
      success: true,
      message: "Traceability data fetched",
      data: {
        product,
        blockchainVerification: "Blockchain hash verification will be added later",
      },
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};