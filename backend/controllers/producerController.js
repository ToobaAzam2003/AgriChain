'use strict';

console.log("producerController loaded");

const { getContract } = require('../gateway/fabricGateway');

exports.registerProducer = async (req, res) => {
    let gateway;

    try {
        const {
            producerID,
            producerName,
            farmLocation,
            contact
        } = req.body;

        // ==========================
        // VALIDATION
        // ==========================
        if (!producerID || !producerName || !farmLocation || !contact) {
            return res.status(400).json({
                success: false,
                error: "Missing required fields"
            });
        }

        // ==========================
        // CONNECT TO FABRIC
        // ==========================
        const connection = await getContract();
        gateway = connection.gateway;
        const contract = connection.contract;

        // ==========================
        // TRANSACTION
        // ==========================
        const result = await contract.submitTransaction(
            'RegisterProducer',
            producerID,
            producerName,
            farmLocation,
            contact
        );

        const response = JSON.parse(result.toString());

        // ==========================
        // RESPONSE
        // ==========================
        res.json({
            success: true,
            message: "Producer registered successfully",
            data: response
        });

    } catch (err) {
        console.error("ERROR:", err);

        res.status(500).json({
            success: false,
            error: err.message
        });

    } finally {
        // ==========================
        // IMPORTANT: CLOSE GATEWAY
        // ==========================
        if (gateway) {
            try {
                gateway.close();
            } catch (closeErr) {
                console.error("Gateway close error:", closeErr);
            }
        }
    }
};