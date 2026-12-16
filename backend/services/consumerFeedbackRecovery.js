'use strict';

const crypto = require('crypto');

const ConsumerFeedback = require('../models/ConsumerFeedback');
const { getOrg2Contract } = require('../gateway/fabricGatewayOrg2');

const INTERVAL_MS = 30 * 1000;
const LEASE_MS = 2 * 60 * 1000;
const BATCH_SIZE = 10;

let recoveryTimer = null;
let isRunning = false;

/**
 * Atomically claims one pending feedback record.
 *
 * A record can be claimed if:
 * - It has never been claimed, or
 * - Its previous processing lease has expired.
 */
async function claimPendingFeedback(feedbackID) {
    const now = new Date();
    const token = crypto.randomUUID();

    const feedback = await ConsumerFeedback.findOneAndUpdate(
        {
            _id: feedbackID,
            ledgerStatus: 'Pending',
            $or: [
                { ledgerProcessingUntil: { $exists: false } },
                { ledgerProcessingUntil: null },
                { ledgerProcessingUntil: { $lte: now } }
            ]
        },
        {
            $set: {
                ledgerProcessingToken: token,
                ledgerProcessingUntil: new Date(now.getTime() + LEASE_MS),
                ledgerLastAttemptAt: now
            },
            $inc: {
                ledgerAttempts: 1
            }
        },
        {
            new: true
        }
    );

    return feedback;
}

/**
 * Submits an already-saved feedback record to Hyperledger Fabric.
 */
async function submitFeedbackToLedger(feedback) {
    let gateway;

    try {
        const connection = await getOrg2Contract();
        gateway = connection.gateway;

        const submitted = await connection.contract.submitAsync(
            'RecordConsumerFeedback',
            {
                arguments: [
                    feedback._id.toString(),
                    feedback.productID.toString(),
                    feedback.feedbackHash
                ]
            }
        );

        const status = await submitted.getStatus();

        if (!status.successful) {
            throw new Error('Feedback transaction did not commit.');
        }

        const result = Buffer.from(
            await submitted.getResult()
        ).toString('utf8');

        const record = JSON.parse(result);

        if (!record.TransactionID) {
            throw new Error(
                'Fabric returned a result without a transaction ID.'
            );
        }

        return record.TransactionID;
    } finally {
        if (gateway) {
            try {
                gateway.close();
            } catch (error) {
                console.error(
                    'Could not close recovery gateway:',
                    error.message
                );
            }
        }
    }
}

/**
 * Processes one claimed feedback record.
 */
async function processFeedback(feedback) {
    const token = feedback.ledgerProcessingToken;

    try {
        const transactionID = await submitFeedbackToLedger(feedback);

        const result = await ConsumerFeedback.updateOne(
            {
                _id: feedback._id,
                ledgerStatus: 'Pending',
                ledgerProcessingToken: token
            },
            {
                $set: {
                    ledgerStatus: 'Recorded',
                    transactionID
                },
                $unset: {
                    ledgerProcessingToken: 1,
                    ledgerProcessingUntil: 1,
                    ledgerLastError: 1
                }
            }
        );

        if (result.modifiedCount === 1) {
            console.log(
                `[Feedback Recovery] Recorded ${feedback._id} on Fabric.`
            );
        }
    } catch (error) {
        console.error(
            `[Feedback Recovery] Failed for ${feedback._id}:`,
            error.message
        );

        // Release the lease so a later cycle can retry.
        await ConsumerFeedback.updateOne(
            {
                _id: feedback._id,
                ledgerStatus: 'Pending',
                ledgerProcessingToken: token
            },
            {
                $set: {
                    ledgerLastError: String(error.message).slice(0, 500)
                },
                $unset: {
                    ledgerProcessingToken: 1,
                    ledgerProcessingUntil: 1
                }
            }
        );
    }
}

/**
 * One recovery cycle.
 */
async function runRecoveryCycle() {
    if (isRunning) {
        return;
    }

    isRunning = true;

    try {
        const pendingRecords = await ConsumerFeedback.find({
            ledgerStatus: 'Pending'
        })
            .select('_id')
            .sort({ createdAt: 1, _id: 1 })
            .limit(BATCH_SIZE)
            .lean();

        if (pendingRecords.length === 0) {
            return;
        }

        for (const item of pendingRecords) {
            const claimedFeedback = await claimPendingFeedback(item._id);

            // Another worker or request may already own this record.
            if (!claimedFeedback) {
                continue;
            }

            await processFeedback(claimedFeedback);
        }
    } catch (error) {
        console.error(
            '[Feedback Recovery] Recovery cycle failed:',
            error.message
        );
    } finally {
        isRunning = false;
    }
}

/**
 * Starts the periodic recovery worker.
 */
function startConsumerFeedbackRecovery() {
    if (recoveryTimer) {
        return;
    }

    console.log(
        '[Feedback Recovery] Worker started. Checking every 30 seconds.'
    );

    // Check existing pending records immediately at startup.
    void runRecoveryCycle();

    recoveryTimer = setInterval(() => {
        void runRecoveryCycle();
    }, INTERVAL_MS);

    // The HTTP server itself keeps the process alive.
    recoveryTimer.unref();
}

module.exports = {
    startConsumerFeedbackRecovery,
    runRecoveryCycle
};