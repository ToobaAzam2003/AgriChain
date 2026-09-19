'use strict';

const mongoose = require('mongoose');

const laboratorySchema = new mongoose.Schema(
    {
        laboratoryID: {
            type: String,
            required: true,
            unique: true,
            trim: true
        },

        fullName: {
            type: String,
            required: true,
            trim: true
        },

        email: {
            type: String,
            required: true,
            unique: true,
            trim: true,
            lowercase: true
        },

        passwordHash: {
            type: String,
            required: true
        },

        labAccreditationNumber: {
            type: String,
            required: true,
            unique: true,
            trim: true
        },

        labLocation: {
            type: String,
            required: true,
            trim: true
        },

        contactNumber: {
            type: String,
            required: true,
            trim: true
        },

        approvalStatus: {
            type: String,
            enum: ['Pending', 'Approved', 'Rejected'],
            default: 'Pending'
        }
    },
    {
        timestamps: true
    }
);

module.exports = mongoose.model(
    'Laboratory',
    laboratorySchema
);