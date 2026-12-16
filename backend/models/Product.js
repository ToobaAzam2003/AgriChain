'use strict';

const mongoose = require('mongoose');

const productSchema = new mongoose.Schema(
    {
        productName: {
            type: String,
            required: true
        },

        category: {
            type: String,
            required: true
        },

        producerID: {
            type: String,
            required: true
        },

        producerName: {
            type: String,
            required: true
        },

        farmLocation: {
            type: String,
            required: true
        },

        harvestDate: {
            type: String,
            required: true
        },

        description: {
            type: String,
            default: ''
        },

        organicStatus: {
            type: String,
            enum: [
                'Pending',
                'Verification Requested',
                'Certified',
                'Rejected'
            ],
            default: 'Pending'
        },

        laboratoryID: {
            type: String,
            default: ''
        },

        laboratoryName: {
            type: String,
            default: ''
        },

        testResult: {
            type: String,
            default: ''
        },

        labRemarks: {
            type: String,
            default: ''
        },

        failureReasons: {
            type: [
                {
                    testName: {
                        type: String,
                        required: true,
                        trim: true,
                    },
                    reason: {
                        type: String,
                        required: true,
                        trim: true,
                    }
                },
            ],
            default: [],
        },

        certificationDate: {
            type: Date,
            default: null
        },

        blockchainHash: {
            type: String,
            default: ''
        }
    },
    {
        timestamps: true
    }
);

module.exports = mongoose.model(
    'Product',
    productSchema
);