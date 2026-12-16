'use strict';

const express = require('express');
const multer = require('multer');
const crypto = require('crypto');

const Product = require('../models/Product');
const ConsumerFeedback = require('../models/ConsumerFeedback');
const { getOrg2Contract } = require('../gateway/fabricGatewayOrg2');

const router = express.Router();
const objectIdPattern = /^[a-f0-9]{24}$/;
const submissionIdPattern = /^[a-f0-9]{32}$/;

const upload = multer({
    storage: multer.memoryStorage(),
    limits: {
        fileSize: 5 * 1024 * 1024,
        files: 1,
        fields: 2,
        fieldSize: 8 * 1024
    }
}).single('receipt');

function sha256(data) {
    return crypto.createHash('sha256').update(data).digest('hex');
}

function receiptType(bytes) {
    if (bytes.subarray(0, 5).toString('ascii') === '%PDF-') {
        return 'application/pdf';
    }

    if (bytes.subarray(0, 8).equals(Buffer.from('89504e470d0a1a0a', 'hex'))) {
        return 'image/png';
    }

    if (bytes.subarray(0, 3).equals(Buffer.from('ffd8ff', 'hex'))) {
        return 'image/jpeg';
    }

    return null;
}

router.get('/:id/feedback', async (req, res, next) => {
    try {
        const productID = req.params.id.toLowerCase();

        if (!objectIdPattern.test(productID)) {
            return res.status(400).json({ message: 'Invalid Product ID.' });
        }

        const entries = await ConsumerFeedback.find({
            productID,
            ledgerStatus: 'Recorded'
        })
            .select('comment createdAt -_id')
            .sort({ createdAt: -1, _id: -1 })
            .limit(50)
            .lean();

        return res.json({ data: entries });
    } catch (error) {
        return next(error);
    }
});

router.post(
    '/:id/feedback',
    (req, res, next) => {
        upload(req, res, (error) => {
            if (!error) return next();

            if (error.code === 'LIMIT_FILE_SIZE') {
                return res.status(413).json({
                    message: 'The receipt must be 5 MB or smaller.'
                });
            }

            return res.status(400).json({
                message: 'Attach one receipt and submit the feedback again.'
            });
        });
    },
    async (req, res, next) => {
        let gateway;

        try {
            const productID = req.params.id.toLowerCase();
            const submissionID = req.body?.submissionID;
            const comment = typeof req.body?.comment === 'string'
                ? req.body.comment.trim()
                : '';

            if (!objectIdPattern.test(productID)) {
                return res.status(400).json({ message: 'Invalid Product ID.' });
            }

            if (typeof submissionID !== 'string' || !submissionIdPattern.test(submissionID)) {
                return res.status(400).json({ message: 'Invalid submission ID.' });
            }

            if (comment.length < 1 || comment.length > 1000) {
                return res.status(400).json({
                    message: 'Enter a comment between 1 and 1,000 characters.'
                });
            }

            const bytes = req.file?.buffer;
            const contentType = bytes ? receiptType(bytes) : null;

            if (!contentType) {
                return res.status(400).json({
                    message: 'Attach a PDF, PNG, or JPEG receipt.'
                });
            }

            const product = await Product.findById(productID)
                .select('organicStatus')
                .lean();

            if (!product) {
                return res.status(404).json({ message: 'Product not found.' });
            }

            if (product.organicStatus !== 'Certified') {
                return res.status(409).json({
                    message: 'Only certified products can receive feedback.'
                });
            }

            // The hash binds the comment and exact receipt bytes to the product.
            const feedbackHash = sha256(JSON.stringify([
                productID,
                comment,
                sha256(bytes)
            ]));

            const filter = { productID, submissionID };
            let feedback = await ConsumerFeedback.findOne(filter);

            if (!feedback) {
                try {
                    feedback = await ConsumerFeedback.create({
                        ...filter,
                        comment,
                        receipt: { contentType, fileData: bytes },
                        feedbackHash
                    });
                } catch (error) {
                    if (error.code !== 11000) throw error;

                    feedback = await ConsumerFeedback.findOne(filter);
                    if (!feedback) throw error;
                }
            }

            if (feedback.feedbackHash !== feedbackHash) {
                return res.status(409).json({
                    message: 'This submission ID was already used with different feedback.'
                });
            }

            if (feedback.ledgerStatus === 'Recorded') {
                return res.json({
                    message: 'Feedback submitted.',
                    transactionID: feedback.transactionID
                });
            }

            try {
                const connection = await getOrg2Contract();
                gateway = connection.gateway;

                const submitted = await connection.contract.submitAsync(
                    'RecordConsumerFeedback',
                    {
                        arguments: [
                            feedback._id.toString(),
                            productID,
                            feedbackHash
                        ]
                    }
                );

                const status = await submitted.getStatus();

                if (!status.successful) {
                    throw new Error('Feedback transaction did not commit.');
                }

                const record = JSON.parse(
    Buffer.from(await submitted.getResult()).toString('utf8')
);

const verified = JSON.parse(
    Buffer.from(
        await connection.contract.evaluateTransaction(
            'ReadConsumerFeedback',
            feedback._id.toString()
        )
    ).toString('utf8')
);

if (
    verified.FeedbackID !== feedback._id.toString() ||
    verified.ProductID !== productID ||
    verified.FeedbackHash !== feedbackHash
) {
    throw new Error('Blockchain feedback verification failed.');
}

                await ConsumerFeedback.updateOne(
    {
        _id: feedback._id,
        ledgerStatus: 'Pending'
    },
    {
        $set: {
            ledgerStatus: 'Recorded',
            transactionID: record.TransactionID
        },
        $unset: {
            ledgerProcessingToken: 1,
            ledgerProcessingUntil: 1,
            ledgerLastError: 1
        }
    }
);

                return res.status(201).json({
                    message: 'Feedback submitted.',
                    transactionID: record.TransactionID
                });
            } catch (error) {
                console.error('Feedback confirmation failed:', error.message);

                return res.status(503).json({
                    message: 'Feedback saved. Tap Retry to confirm it on the blockchain.'
                });
            }
        } catch (error) {
            return next(error);
        } finally {
            if (gateway) {
                try {
                    gateway.close();
                } catch (error) {
                    console.error('Could not close feedback gateway:', error.message);
                }
            }
        }
    }
);

module.exports = router;