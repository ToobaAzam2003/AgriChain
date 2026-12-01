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

        // Original upload before verification;
        // combined PDF after cover generation.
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

        // Preserve the uploaded PDF unchanged.
        originalFileName: {
            type: String
        },

        originalFileData: {
            type: Buffer
        },

        originalFileHash: {
            type: String
        },

        coverCreatedAt: {
            type: Date
        },

        coverDecision: {
            type: String
        },

        coverRemarks: {
            type: String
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