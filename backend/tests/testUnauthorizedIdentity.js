
'use strict';

const grpc = require('@grpc/grpc-js');
const {
    connect,
    signers
} = require('@hyperledger/fabric-gateway');

const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

async function testUnauthorizedIdentity() {
    let gateway;
    let client;

    try {
        console.log('\n======================================');
        console.log(' UNAUTHORIZED FABRIC IDENTITY TEST');
        console.log('======================================\n');

        // =========================================
        // ORG1 ADMIN IDENTITY PATHS
        // =========================================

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

        // =========================================
        // CHECK REQUIRED FILES
        // =========================================

        if (!fs.existsSync(certPath)) {
            throw new Error(`Certificate not found: ${certPath}`);
        }

        if (!fs.existsSync(keyDir)) {
            throw new Error(`Private key directory not found: ${keyDir}`);
        }

        if (!fs.existsSync(tlsPath)) {
            throw new Error(`TLS certificate not found: ${tlsPath}`);
        }

        const keyFiles = fs.readdirSync(keyDir);

        if (keyFiles.length === 0) {
            throw new Error('No private key found in Org1 keystore.');
        }

        const keyFile = keyFiles[0];

        // =========================================
        // LOAD ORG1 ADMIN CERTIFICATE AND KEY
        // =========================================

        const privateKey = crypto.createPrivateKey(
            fs.readFileSync(path.join(keyDir, keyFile))
        );

        const identity = {
            mspId: 'Org1MSP',
            credentials: fs.readFileSync(certPath)
        };

        const signer = signers.newPrivateKeySigner(privateKey);

        // =========================================
        // CONNECT TO ORG1 PEER
        // =========================================

        client = new grpc.Client(
            'localhost:7051',
            grpc.credentials.createSsl(
                fs.readFileSync(tlsPath)
            ),
            {
                'grpc.ssl_target_name_override':
                    'peer0.org1.example.com'
            }
        );

        gateway = connect({
            client,
            identity,
            signer
        });

        console.log('Connected using Org1 Admin identity.');
        console.log('MSP Identity: Org1MSP');

        // =========================================
        // GET CHANNEL AND CHAINCODE CONTRACT
        // =========================================

        const network = gateway.getNetwork('agri-channel');
        const contract = network.getContract('agrichain');

        console.log('\nChannel: agri-channel');
        console.log('Chaincode: agrichain');

        // =========================================
        // ATTEMPT UNAUTHORIZED TRANSACTION
        // =========================================

        console.log('\nAttempting RecordVerification...');
        console.log(
            'Expected result: Rejection because Org1MSP is not Org2MSP.'
        );

        await contract.submitTransaction(
            'RecordVerification',
            'UNAUTHORIZED-TEST-001',
            'Unauthorized Test Product',
            'Honey',
            'TEST-PRODUCER',
            'Abbottabad',
            '2026-12-15',
            'TEST-LAB',
            'Passed',
            'Certified',
            'Unauthorized identity test',
            '2026-12-15',
            'a'.repeat(64)
        );

        // If execution reaches here, the transaction was accepted.
        console.log('\n======================================');
        console.log(' TEST FAILED');
        console.log('======================================');

        console.log(
            'Org1 unexpectedly submitted the RecordVerification transaction.'
        );

        console.log(
            'Investigate the chaincode authorization implementation.'
        );

    } catch (error) {
        // =========================================
        // DETAILED ERROR INFORMATION
        // =========================================

        console.log('\n======================================');
        console.log(' TRANSACTION REJECTED');
        console.log('======================================');

        console.log('\n--- DETAILED FABRIC ERROR ---');

        console.log('Error name:', error.name);
        console.log('Error message:', error.message);
        console.log('Error details:', error.details);
        console.log('Error cause:', error.cause);

        if (error.metadata) {
            console.log(
                'Error metadata:',
                error.metadata.getMap
                    ? error.metadata.getMap()
                    : error.metadata
            );
        }

        console.log(
            'Error properties:',
            Object.keys(error)
        );

        console.log('\nError stack:');
        console.log(error.stack);

        // =========================================
        // CHECK WHETHER MSP AUTHORIZATION FAILED
        // =========================================

        const errorText = [
    error.message,
    ...(Array.isArray(error.details)
        ? error.details.map(detail => detail.message)
        : [error.details]),
    error.cause?.message,
    error.stack
]
    .filter(Boolean)
    .join('\n');

        const authorizationRejected =
            errorText.includes(
                'Only Org2 members can perform this operation'
            ) ||
            errorText.includes(
                'Access denied. Only Org2 members'
            );

        console.log('\n======================================');

        if (authorizationRejected) {
            console.log(' RESULT: PASS');
            console.log(
                'Org1 was correctly rejected by chaincode MSP authorization.'
            );
        } else {
            console.log(' RESULT: INCONCLUSIVE');
            console.log(
                'The transaction failed, but the Org2 authorization rejection was not confirmed.'
            );
        }

        console.log('======================================');

    } finally {
        // =========================================
        // CLOSE CONNECTIONS
        // =========================================

        if (gateway) {
            gateway.close();
        }

        if (client) {
            client.close();
        }
    }
}

testUnauthorizedIdentity();
