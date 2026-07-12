//flutter run -d web-server --web-hostname 0.0.0.0
'use strict';

const { Contract } = require('fabric-contract-api');
const stringify = require('json-stringify-deterministic');
const sortKeysRecursive = require('sort-keys-recursive');

class AgriChain extends Contract {

    // ============================================================
    // INITIALIZE LEDGER
    // ============================================================

    async InitLedger(ctx) {
        console.info('============= AgriChain Ledger Initialized =============');
    }

    // ============================================================
    // MSP AUTHORIZATION HELPERS
    // ============================================================

    _getClientIdentity(ctx) {

        return {
            id: ctx.clientIdentity.getID(),
            mspId: ctx.clientIdentity.getMSPID()
        };
    }

    _requireOrg1(ctx) {

        const mspId = ctx.clientIdentity.getMSPID();

        if (mspId !== "Org1MSP") {
            throw new Error(
                "Access denied. Only Org1 members can perform this operation."
            );
        }
    }

    _requireOrg2(ctx) {

        const mspId = ctx.clientIdentity.getMSPID();

        if (mspId !== "Org2MSP") {
            throw new Error(
                "Access denied. Only Org2 members can perform this operation."
            );
        }
    }

    // ============================================================
    // PRODUCER MODULE
    // ============================================================

    async RegisterProducer(
        ctx,
        producerID,
        producerName,
        farmLicenseNumber,
        farmLocation,
        contactNumber
    ) {

        // Only Org1 can register producers
        this._requireOrg1(ctx);

        const exists = await this.RecordExists(ctx, producerID);

        if (exists) {
            throw new Error(`Producer ${producerID} already exists`);
        }

        const producer = {
            DocType: "Producer",
            ProducerID: producerID,
            ProducerName: producerName,
            FarmLicenseNumber: farmLicenseNumber,
            FarmLocation: farmLocation,
            ContactNumber: contactNumber
        };

        console.log("===== REGISTER PRODUCER =====");

        await ctx.stub.putState(
            producerID,
            Buffer.from(stringify(sortKeysRecursive(producer)))
        );

        console.log("===== SAVED SUCCESSFULLY =====");

        return JSON.stringify(producer);
    }

    async ReadProducer(ctx, producerID) {

        const producerJSON = await ctx.stub.getState(producerID);

        if (!producerJSON || producerJSON.length === 0) {
            throw new Error(`Producer ${producerID} does not exist`);
        }

        return producerJSON.toString();
    }
    async UpdateProducer(
    ctx,
    producerID,
    producerName,
    farmLicenseNumber,
    farmLocation,
    contactNumber
) {

    this._requireOrg1(ctx);

    const exists = await this.RecordExists(ctx, producerID);

    if (!exists) {
        throw new Error(`Producer ${producerID} does not exist`);
    }

    const producer = {
        DocType: "Producer",
        ProducerID: producerID,
        ProducerName: producerName,
        FarmLicenseNumber: farmLicenseNumber,
        FarmLocation: farmLocation,
        ContactNumber: contactNumber
    };

    await ctx.stub.putState(
        producerID,
        Buffer.from(stringify(sortKeysRecursive(producer)))
    );

    return JSON.stringify(producer);
}

    async DeleteProducer(ctx, producerID) {

        // Only Org1 can delete producers
        this._requireOrg1(ctx);

        const exists = await this.RecordExists(ctx, producerID);

        if (!exists) {
            throw new Error(`Producer ${producerID} does not exist`);
        }

        await ctx.stub.deleteState(producerID);

        return `Producer ${producerID} deleted successfully`;
    }

    async GetAllProducers(ctx) {

        return await this.GetByDocType(ctx, "Producer");
    }

    // ============================================================
    // LABORATORY MODULE
    // ============================================================

    async RegisterLaboratory(
    ctx,
    laboratoryID,
    laboratoryName,
    accreditationNumber,
    laboratoryLocation,
    contactNumber
) {

    this._requireOrg2(ctx);

    const exists = await this.RecordExists(ctx, laboratoryID);

    if (exists) {
        throw new Error(`Laboratory ${laboratoryID} already exists`);
    }

    const laboratory = {
        DocType: "Laboratory",
        LaboratoryID: laboratoryID,
        LaboratoryName: laboratoryName,
        AccreditationNumber: accreditationNumber,
        LaboratoryLocation: laboratoryLocation,
        ContactNumber: contactNumber
    };

    await ctx.stub.putState(
        laboratoryID,
        Buffer.from(stringify(sortKeysRecursive(laboratory)))
    );

    return JSON.stringify(laboratory);
}
    async ReadLaboratory(ctx, laboratoryID) {

        const labJSON = await ctx.stub.getState(laboratoryID);

        if (!labJSON || labJSON.length === 0) {
            throw new Error(`Laboratory ${laboratoryID} does not exist`);
        }

        return labJSON.toString();
    }
       async UpdateLaboratory(
    ctx,
    laboratoryID,
    laboratoryName,
    accreditationNumber,
    laboratoryLocation,
    contactNumber
) {

    this._requireOrg2(ctx);

    const exists = await this.RecordExists(ctx, laboratoryID);

    if (!exists) {
        throw new Error(`Laboratory ${laboratoryID} does not exist`);
    }

    const laboratory = {
        DocType: "Laboratory",
        LaboratoryID: laboratoryID,
        LaboratoryName: laboratoryName,
        AccreditationNumber: accreditationNumber,
        LaboratoryLocation: laboratoryLocation,
        ContactNumber: contactNumber
    };

    await ctx.stub.putState(
        laboratoryID,
        Buffer.from(stringify(sortKeysRecursive(laboratory)))
    );

    return JSON.stringify(laboratory);
}
    async DeleteLaboratory(ctx, laboratoryID) {

        // Only Org2 can delete laboratories
        this._requireOrg2(ctx);

        const exists = await this.RecordExists(ctx, laboratoryID);

        if (!exists) {
            throw new Error(`Laboratory ${laboratoryID} does not exist`);
        }

        await ctx.stub.deleteState(laboratoryID);

        return `Laboratory ${laboratoryID} deleted successfully`;
    }

    async GetAllLaboratories(ctx) {

        return await this.GetByDocType(ctx, "Laboratory");
    }

    // ============================================================
    // PRODUCT MODULE
    // ============================================================

    async RegisterProduct(
        ctx,
        productID,
        productName,
        category,
        producerID,
        farmLocation,
        harvestDate
    ) {

        // Only Org1 (Producer) can register products
        this._requireOrg1(ctx);

        const exists = await this.RecordExists(ctx, productID);

        if (exists) {
            throw new Error(`Product ${productID} already exists`);
        }

        // Verify producer exists
        const producerExists = await this.RecordExists(ctx, producerID);

        if (!producerExists) {
            throw new Error(`Producer ${producerID} does not exist`);
        }

        const product = {

            DocType: "Product",

            ProductID: productID,

            ProductName: productName,

            Category: category,

            ProducerID: producerID,

            FarmLocation: farmLocation,

            HarvestDate: harvestDate,

            OrganicStatus: "Pending",

            LaboratoryID: "",

            TestResult: "",

            CertificationDate: "",

            QRCode: productID
        };

        await ctx.stub.putState(
            productID,
            Buffer.from(stringify(sortKeysRecursive(product)))
        );

        return JSON.stringify(product);
    }

    async ReadProduct(ctx, productID) {

        const productJSON = await ctx.stub.getState(productID);

        if (!productJSON || productJSON.length === 0) {
            throw new Error(`Product ${productID} does not exist`);
        }

        return productJSON.toString();
    }
        async UpdateProduct(
        ctx,
        productID,
        productName,
        category,
        producerID,
        farmLocation,
        harvestDate
    ) {

        // Only Org1 (Producer) can update products
        this._requireOrg1(ctx);

        const exists = await this.RecordExists(ctx, productID);

        if (!exists) {
            throw new Error(`Product ${productID} does not exist`);
        }

        const productJSON = await this.ReadProduct(ctx, productID);

        const product = JSON.parse(productJSON);

        product.ProductName = productName;
        product.Category = category;
        product.ProducerID = producerID;
        product.FarmLocation = farmLocation;
        product.HarvestDate = harvestDate;

        await ctx.stub.putState(
            productID,
            Buffer.from(stringify(sortKeysRecursive(product)))
        );

        return JSON.stringify(product);
    }

    async DeleteProduct(ctx, productID) {

        // Only Org1 (Producer) can delete products
        this._requireOrg1(ctx);

        const exists = await this.RecordExists(ctx, productID);

        if (!exists) {
            throw new Error(`Product ${productID} does not exist`);
        }

        await ctx.stub.deleteState(productID);

        return `Product ${productID} deleted successfully`;
    }

    async GetAllProducts(ctx) {

        return await this.GetByDocType(ctx, "Product");
    }

    // ============================================================
    // ORGANIC CERTIFICATION MODULE
    // ============================================================

    async SubmitTestResult(
        ctx,
        productID,
        laboratoryID,
        testResult
    ) {

        // Only Org2 (Laboratory) can submit test results
        this._requireOrg2(ctx);

        const productJSON = await this.ReadProduct(ctx, productID);

        const product = JSON.parse(productJSON);

        const laboratoryExists = await this.RecordExists(ctx, laboratoryID);

        if (!laboratoryExists) {
            throw new Error(`Laboratory ${laboratoryID} does not exist`);
        }

        product.LaboratoryID = laboratoryID;
        product.TestResult = testResult;

        await ctx.stub.putState(
            productID,
            Buffer.from(stringify(sortKeysRecursive(product)))
        );

        return JSON.stringify(product);
    }
        async ApproveCertification(
        ctx,
        productID,
        certificationDate
    ) {

        // Only Org1 can approve certification
        // (In a production system, this should be restricted
        // to an Admin identity using Fabric CA attributes.)
        this._requireOrg1(ctx);

        const productJSON = await this.ReadProduct(ctx, productID);

        const product = JSON.parse(productJSON);

        product.OrganicStatus = "Certified";
        product.CertificationDate = certificationDate;

        await ctx.stub.putState(
            productID,
            Buffer.from(stringify(sortKeysRecursive(product)))
        );

        return JSON.stringify(product);
    }

    async RejectCertification(
        ctx,
        productID,
        certificationDate
    ) {

        // Only Org1 can reject certification
        // (Later we'll replace this with a role-based Admin check.)
        this._requireOrg1(ctx);

        const productJSON = await this.ReadProduct(ctx, productID);

        const product = JSON.parse(productJSON);

        product.OrganicStatus = "Rejected";
        product.CertificationDate = certificationDate;

        await ctx.stub.putState(
            productID,
            Buffer.from(stringify(sortKeysRecursive(product)))
        );

        return JSON.stringify(product);
    }

    // ============================================================
    // CONSUMER TRACEABILITY MODULE
    // ============================================================

    async TraceProduct(ctx, productID) {

        const productJSON = await this.ReadProduct(ctx, productID);
        const product = JSON.parse(productJSON);

        const producerJSON = await this.ReadProducer(ctx, product.ProducerID);
        const producer = JSON.parse(producerJSON);

        let laboratory = null;

        if (product.LaboratoryID !== "") {

            const labJSON = await this.ReadLaboratory(
                ctx,
                product.LaboratoryID
            );

            laboratory = JSON.parse(labJSON);
        }

        const traceability = {
            Producer: producer,
            Product: product,
            Laboratory: laboratory
        };

        return JSON.stringify(traceability);
    }

    async VerifyQRCode(ctx, qrCode) {

        return await this.TraceProduct(ctx, qrCode);
    }
        // ============================================================
    // COMMON QUERY FUNCTION
    // ============================================================

    async GetByDocType(ctx, docType) {

        const results = [];

        const iterator = await ctx.stub.getStateByRange('', '');

        try {

            let result = await iterator.next();

            while (!result.done) {

                const value = result.value.value.toString('utf8');

                try {

                    const record = JSON.parse(value);

                    if (record.DocType === docType) {
                        results.push(record);
                    }

                } catch (err) {
                    console.log(err);
                }

                result = await iterator.next();
            }

        } finally {

            await iterator.close();
        }

        return JSON.stringify(results);
    }

       // ============================================================
    // UTILITY FUNCTIONS
    // ============================================================

    async RecordExists(ctx, id) {

        const data = await ctx.stub.getState(id);

        return data && data.length > 0;
    }

}

module.exports = AgriChain;