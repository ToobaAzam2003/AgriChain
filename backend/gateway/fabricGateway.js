'use strict';

const grpc = require('@grpc/grpc-js');
const {
    connect,
    signers
} = require('@hyperledger/fabric-gateway');

const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

// ======================================================
// FABRIC NETWORK CONFIGURATION
// ======================================================

const channelName = 'agri-channel';
const chaincodeName = 'agrichain';
const mspId = 'Org1MSP';

// ======================================================
// CRYPTO MATERIAL PATHS
// ======================================================

const userHome =
    process.env.USERPROFILE ||
    process.env.HOME;

const cryptoPath = path.resolve(
    userHome,
    'fabric-samples',
    'test-network',
    'organizations',
    'peerOrganizations',
    'org1.example.com'
);

const certPath = path.join(
    cryptoPath,
    'users',
    'Admin@org1.example.com',
    'msp',
    'signcerts',
    'cert.pem'
);

const keyDir = path.join(
    cryptoPath,
    'users',
    'Admin@org1.example.com',
    'msp',
    'keystore'
);

const tlsPath = path.join(
    cryptoPath,
    'peers',
    'peer0.org1.example.com',
    'tls',
    'ca.crt'
);

// ======================================================
// PEER CONFIGURATION
// ======================================================

const peerEndpoint = 'localhost:7051';
const peerHostAlias = 'peer0.org1.example.com';

// ======================================================
// CONNECT TO FABRIC
// ======================================================

async function getContract() {
    /*
     * Check Fabric files only when a blockchain operation
     * actually requests a Fabric connection.
     */

    if (!fs.existsSync(keyDir)) {
        throw new Error(
            'Hyperledger Fabric is not configured on this computer. ' +
            'The Fabric integration will be completed by the blockchain developer.'
        );
    }

    if (!fs.existsSync(certPath)) {
        throw new Error(
            `Fabric identity certificate was not found: ${certPath}`
        );
    }

    if (!fs.existsSync(tlsPath)) {
        throw new Error(
            `Fabric TLS certificate was not found: ${tlsPath}`
        );
    }

    const keyFiles = fs.readdirSync(keyDir);

    if (keyFiles.length === 0) {
        throw new Error(
            'No Hyperledger Fabric private key was found.'
        );
    }

    const keyPath = path.join(
        keyDir,
        keyFiles[0]
    );

    // TLS certificate
    const tlsRootCert = fs.readFileSync(tlsPath);

    // gRPC client
    const client = new grpc.Client(
        peerEndpoint,
        grpc.credentials.createSsl(tlsRootCert),
        {
            'grpc.ssl_target_name_override': peerHostAlias
        }
    );

    // Fabric identity
    const identity = {
        mspId,
        credentials: fs.readFileSync(certPath)
    };

    // Private key
    const privateKey = crypto.createPrivateKey(
        fs.readFileSync(keyPath)
    );

    const signer = signers.newPrivateKeySigner(
        privateKey
    );

    // Fabric gateway
    const gateway = connect({
        client,
        identity,
        signer
    });

    // Channel
    const network = gateway.getNetwork(
        channelName
    );

    // Smart contract
    const contract = network.getContract(
        chaincodeName
    );

    return {
        gateway,
        contract
    };
}

module.exports = {
    getContract
};