'use strict';

const grpc = require('@grpc/grpc-js');
const { connect, signers } = require('@hyperledger/fabric-gateway');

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

const cryptoPath = path.resolve(
    process.env.HOME,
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
    'users/Admin@org1.example.com/msp/keystore'
);

const keyFile = fs.readdirSync(keyDir)[0];

const keyPath = path.join(
    keyDir,
    keyFile
);

const tlsPath = path.join(
    cryptoPath,
    'peers/peer0.org1.example.com/tls/ca.crt'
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

    // TLS Certificate
    const tlsRootCert = fs.readFileSync(tlsPath);

    // gRPC Client
    const client = new grpc.Client(
        peerEndpoint,
        grpc.credentials.createSsl(tlsRootCert),
        {
            'grpc.ssl_target_name_override': peerHostAlias,
        }
    );

    // Identity
    const identity = {
        mspId,
        credentials: fs.readFileSync(certPath),
    };

    // Private Key
    const privateKey = crypto.createPrivateKey(
        fs.readFileSync(keyPath)
    );

    const signer = signers.newPrivateKeySigner(privateKey);

    // Gateway
    const gateway = connect({
        client,
        identity,
        signer,
    });

    // Network
    const network = gateway.getNetwork(channelName);

    // Smart Contract
    const contract = network.getContract(chaincodeName);

    return {
        gateway,
        contract
    };
}

module.exports = {
    getContract,
};