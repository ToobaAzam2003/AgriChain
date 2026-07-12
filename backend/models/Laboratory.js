const mongoose = require("mongoose");

const laboratorySchema = new mongoose.Schema(
{
    laboratoryID: {
        type: String,
        unique: true,
        required: true,
    },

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

    labAccreditationNumber: {
        type: String,
        required: true,
    },

    labLocation: {
        type: String,
        required: true,
    },

    contactNumber: {
        type: String,
        required: true,
    },

    approvalStatus: {
        type: String,
        enum: ["Pending","Approved","Rejected"],
        default: "Pending",
    }
},
{ timestamps: true }
);

module.exports = mongoose.model("Laboratory", laboratorySchema);