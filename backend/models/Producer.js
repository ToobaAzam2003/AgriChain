const mongoose = require("mongoose");

const producerSchema = new mongoose.Schema(
{
    fullName: {
        type: String,
        required: true,
    },

    email: {
        type: String,
        required: true,
        unique: true,
    },

    passwordHash: {
        type: String,
        required: true,
    },

    farmLicenseNumber: {
        type: String,
        required: true,
    },

    farmLocation: {
        type: String,
        required: true,
    },

    contactNumber: {
        type: String,
        required: true,
    },

    approvalStatus: {
        type: String,
        enum: ["Pending", "Approved", "Rejected"],
        default: "Pending",
    }
},
{
    timestamps: true
}
);

module.exports = mongoose.model("Producer", producerSchema);