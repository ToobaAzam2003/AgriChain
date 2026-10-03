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
const mspId = 'Org2MSP';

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
    'org2.example.com'
);

const certPath = path.join(
    cryptoPath,
    'users',
    'Admin@org2.example.com',
    'msp',
    'signcerts',
    'cert.pem'
);

const keyDir = path.join(
    cryptoPath,
    'users',
    'Admin@org2.example.com',
    'msp',
    'keystore'
);

const tlsPath = path.join(
    cryptoPath,
    'peers',
    'peer0.org2.example.com',
    'tls',
    'ca.crt'
);

// ======================================================
// PEER CONFIGURATION
// ======================================================

const peerEndpoint = 'localhost:9051';
const peerHostAlias = 'peer0.org2.example.com';

// ======================================================
// CONNECT TO FABRIC USING ORG2 ADMIN
// ======================================================

async function getOrg2Contract() {

    if (!fs.existsSync(keyDir)) {
        throw new Error(
            'Org2 Fabric configuration is not available.'
        );
    }

    if (!fs.existsSync(certPath)) {
        throw new Error(
            `Org2 Fabric identity certificate was not found: ${certPath}`
        );
    }

    if (!fs.existsSync(tlsPath)) {
        throw new Error(
            `Org2 Fabric TLS certificate was not found: ${tlsPath}`
        );
    }

    const keyFiles = fs.readdirSync(keyDir);

    if (keyFiles.length === 0) {
        throw new Error(
            'No Org2 Fabric private key was found.'
        );
    }

    const keyPath = path.join(
        keyDir,
        keyFiles[0]
    );

    const tlsRootCert = fs.readFileSync(tlsPath);

    const client = new grpc.Client(
        peerEndpoint,
        grpc.credentials.createSsl(tlsRootCert),
        {
            'grpc.ssl_target_name_override': peerHostAlias
        }
    );

    const identity = {
        mspId,
        credentials: fs.readFileSync(certPath)
    };

    const privateKey = crypto.createPrivateKey(
        fs.readFileSync(keyPath)
    );

    const signer = signers.newPrivateKeySigner(
        privateKey
    );

    const gateway = connect({
        client,
        identity,
        signer
    });

    const network = gateway.getNetwork(
        channelName
    );

    const contract = network.getContract(
        chaincodeName
    );

    return {
        gateway,
        contract
    };
}

module.exports = {
    getOrg2Contract
};
