'use strict';

const grpc = require('@grpc/grpc-js');
const { connect, signers } = require('@hyperledger/fabric-gateway');
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');

// ==========================
// CONFIG
// ==========================
const channelName = 'agri-channel';
const chaincodeName = 'agrichain';
const mspId = 'Org1MSP';

const peerEndpoint = process.env.PEER_ENDPOINT || 'localhost:7051';
const peerHostAlias = 'peer0.org1.example.com';

// ==========================
// CRYPTO PATHS
// ==========================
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
    'Admin@org1.example.com-cert.pem'
);

const keyDirectoryPath = path.join(
    cryptoPath,
    'users',
    'Admin@org1.example.com',
    'msp',
    'keystore'
);

const tlsCertPath = path.join(
    cryptoPath,
    'peers',
    'peer0.org1.example.com',
    'tls',
    'ca.crt'
);

// ==========================
// MAIN FUNCTION
// ==========================
async function getContract() {
    try {

        // ==========================
        // TLS CERT
        // ==========================
        const tlsRootCert = fs.readFileSync(tlsCertPath);

        const client = new grpc.Client(
            peerEndpoint,
            grpc.credentials.createSsl(tlsRootCert),
            {
                'grpc.ssl_target_name_override': peerHostAlias
            }
        );

        // ==========================
        // IDENTITY
        // ==========================
        const cert = fs.readFileSync(certPath);

        const identity = {
            mspId,
            credentials: cert
        };

        // ==========================
        // PRIVATE KEY (SAFE FIXED)
        // ==========================
        const keyFiles = fs.readdirSync(keyDirectoryPath)
            .filter(file => file.endsWith('_sk'));

        if (keyFiles.length === 0) {
            throw new Error('Private key not found in keystore');
        }

        const privateKeyPath = path.join(keyDirectoryPath, keyFiles[0]);
        const privateKeyPem = fs.readFileSync(privateKeyPath);

        const privateKey = crypto.createPrivateKey(privateKeyPem);
        const signer = signers.newPrivateKeySigner(privateKey);

        // ==========================
        // GATEWAY CONNECTION
        // ==========================
        const gateway = connect({
            client,
            identity,
            signer
        });

        const network = gateway.getNetwork(channelName);
        const contract = network.getContract(chaincodeName);

        // ==========================
        // RETURN BOTH (IMPORTANT)
        // ==========================
        return {
            gateway,
            contract
        };

    } catch (error) {
        console.error('Fabric Gateway Error:', error);
        throw error;
    }
}

module.exports = {
    getContract
};