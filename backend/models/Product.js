const mongoose = require("mongoose");

const productSchema = new mongoose.Schema(
  {
    productID: {
      type: String,
      required: true,
      unique: true,
    },
    productName: {
      type: String,
      required: true,
    },
    category: String,
    producerID: String,
    producerName: String,
    producerEmail: String,
    farmLocation: String,
    harvestDate: String,
    description: String,
    organicStatus: {
      type: String,
      enum: ["Pending", "Verification Requested", "Certified", "Rejected"],
      default: "Pending",
    },
    blockchainHash: String,
  },
  { timestamps: true }
);

module.exports = mongoose.model("Product", productSchema);