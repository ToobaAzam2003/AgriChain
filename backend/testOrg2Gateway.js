'use strict';

const {
    getOrg2Contract
} = require('./gateway/fabricGatewayOrg2');

async function test() {
    let gateway;

    try {
        const result = await getOrg2Contract();

        gateway = result.gateway;
        const contract = result.contract;

        const response = await contract.evaluateTransaction(
            'GetAllLaboratories'
        );

        console.log('Org2 Gateway Connected Successfully!');
        console.log(
            'Laboratories:',
            response.toString()
        );

    } catch (error) {
        console.error('Org2 Gateway Test Failed:');
        console.error(error);

    } finally {
        if (gateway) {
            gateway.close();
        }
    }
}

test();
