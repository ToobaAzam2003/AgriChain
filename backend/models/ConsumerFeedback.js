'use strict';

const mongoose = require('mongoose');

const consumerFeedbackSchema = new mongoose.Schema(
    {
        productID: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'Product',
            required: true
        },
        submissionID: {
            type: String,
            required: true
        },
        comment: {
            type: String,
            required: true,
            trim: true,
            maxlength: 1000
        },
        receipt: {
            contentType: {
                type: String,
                required: true
            },
            fileData: {
                type: Buffer,
                required: true,
                select: false
            }
        },
        feedbackHash: {
            type: String,
            required: true
        },
        ledgerStatus: {
            type: String,
            enum: ['Pending', 'Recorded'],
            default: 'Pending',
            required: true
        },
        transactionID: String
    },
    { timestamps: true }
);

consumerFeedbackSchema.index(
    { productID: 1, submissionID: 1 },
    { unique: true }
);

consumerFeedbackSchema.index({
    productID: 1,
    ledgerStatus: 1,
    createdAt: -1
});

module.exports = mongoose.model(
    'ConsumerFeedback',
    consumerFeedbackSchema
);