'use strict';

const mongoose = require('mongoose');

const labReportSchema = new mongoose.Schema(
    {
        productID: {
            type: String,
            required: true,
            index: true
        },

        laboratoryID: {
            type: String,
            required: true,
            index: true
        },

        fileName: {
            type: String,
            required: true
        },

        contentType: {
            type: String,
            default: 'application/pdf'
        },

        fileData: {
            type: Buffer,
            required: true
        },

        fileHash: {
            type: String,
            required: true,
            index: true
        },

        uploadedAt: {
            type: Date,
            default: Date.now
        }
    },
    {
        timestamps: true
    }
);

module.exports = mongoose.model(
    'LabReport',
    labReportSchema
);
