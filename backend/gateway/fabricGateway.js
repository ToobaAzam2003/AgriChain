const grpc = require('@grpc/grpc-js');
const {
    connect,
    signers
} = require('@hyperledger/fabric-gateway');

const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const channelName = 'agri-channel';
const chaincodeName = 'agrichain';
const mspId = 'Org1MSP';

const cryptoPath = path.resolve(
    __dirname,
    '../../fabric-samples/test-network/organizations/peerOrganizations/org1.example.com'
);

const certPath = path.join(
    cryptoPath,
    'users/Admin@org1.example.com/msp/signcerts/Admin@org1.example.com-cert.pem'
);

const keyPath = path.join(
    cryptoPath,
    'users/Admin@org1.example.com/msp/keystore/priv_sk'
);

const tlsPath = path.join(
    cryptoPath,
    'peers/peer0.org1.example.com/tls/ca.crt'
);

const peerEndpoint = 'localhost:7051';
const peerHostAlias = 'peer0.org1.example.com';

async function getContract() {

    const tlsRootCert = fs.readFileSync(tlsPath);

    const client = new grpc.Client(
        peerEndpoint,
        grpc.credentials.createSsl(tlsRootCert),
        {
            'grpc.ssl_target_name_override': peerHostAlias,
        }
    );

    const identity = {
        mspId,
        credentials: fs.readFileSync(certPath),
    };

    const privateKey = crypto.createPrivateKey(
        fs.readFileSync(keyPath)
    );

    const signer = signers.newPrivateKeySigner(privateKey);

    const gateway = connect({
        client,
        identity,
        signer,
    });

    const network = gateway.getNetwork(channelName);

    return network.getContract(chaincodeName);
}

module.exports = {
    getContract,
};