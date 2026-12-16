//flutter run -d web-server --web-hostname 0.0.0.0``
/*Fabric transaction ID:
a Fabric transaction ID is an identifier, 
not a cryptographic hash of the product contents. 
But if your existing field is named blockchainHash,
 we can store the transaction ID there without changing your database/UI structure.*/
'use strict';

const { Contract } = require('fabric-contract-api');
const stringify = require('json-stringify-deterministic');
const sortKeysRecursive = require('sort-keys-recursive');

class AgriChain extends Contract {

    // ============================================================
    // INITIALIZE LEDGER
    // ============================================================

    async InitLedger(ctx) {
        console.info(
            '============= AgriChain Ledger Initialized ============='
        );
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

        const exists =
            await this.RecordExists(ctx, producerID);

        if (exists) {
            throw new Error(
                `Producer ${producerID} already exists`
            );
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
            Buffer.from(
                stringify(
                    sortKeysRecursive(producer)
                )
            )
        );

        console.log("===== SAVED SUCCESSFULLY =====");

        return JSON.stringify(producer);
    }


    async ReadProducer(ctx, producerID) {

        const producerJSON =
            await ctx.stub.getState(producerID);

        if (!producerJSON || producerJSON.length === 0) {

            throw new Error(
                `Producer ${producerID} does not exist`
            );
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

        const exists =
            await this.RecordExists(ctx, producerID);

        if (!exists) {

            throw new Error(
                `Producer ${producerID} does not exist`
            );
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
            Buffer.from(
                stringify(
                    sortKeysRecursive(producer)
                )
            )
        );

        return JSON.stringify(producer);
    }


    async DeleteProducer(ctx, producerID) {

        // Only Org1 can delete producers
        this._requireOrg1(ctx);

        const exists =
            await this.RecordExists(ctx, producerID);

        if (!exists) {

            throw new Error(
                `Producer ${producerID} does not exist`
            );
        }

        await ctx.stub.deleteState(producerID);

        return `Producer ${producerID} deleted successfully`;
    }


    async GetAllProducers(ctx) {

        return await this.GetByDocType(
            ctx,
            "Producer"
        );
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

        // Only Org2 can register laboratories
        this._requireOrg2(ctx);

        const exists =
            await this.RecordExists(ctx, laboratoryID);

        if (exists) {

            throw new Error(
                `Laboratory ${laboratoryID} already exists`
            );
        }

        const laboratory = {

            DocType: "Laboratory",

            LaboratoryID: laboratoryID,

            LaboratoryName: laboratoryName,

            AccreditationNumber:
                accreditationNumber,

            LaboratoryLocation:
                laboratoryLocation,

            ContactNumber:
                contactNumber

        };

        await ctx.stub.putState(
            laboratoryID,
            Buffer.from(
                stringify(
                    sortKeysRecursive(laboratory)
                )
            )
        );

        return JSON.stringify(laboratory);
    }


    async ReadLaboratory(ctx, laboratoryID) {

        const labJSON =
            await ctx.stub.getState(laboratoryID);

        if (!labJSON || labJSON.length === 0) {

            throw new Error(
                `Laboratory ${laboratoryID} does not exist`
            );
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

        const exists =
            await this.RecordExists(ctx, laboratoryID);

        if (!exists) {

            throw new Error(
                `Laboratory ${laboratoryID} does not exist`
            );
        }

        const laboratory = {

            DocType: "Laboratory",

            LaboratoryID: laboratoryID,

            LaboratoryName: laboratoryName,

            AccreditationNumber:
                accreditationNumber,

            LaboratoryLocation:
                laboratoryLocation,

            ContactNumber:
                contactNumber

        };

        await ctx.stub.putState(
            laboratoryID,
            Buffer.from(
                stringify(
                    sortKeysRecursive(laboratory)
                )
            )
        );

        return JSON.stringify(laboratory);
    }


    async DeleteLaboratory(ctx, laboratoryID) {

        // Only Org2 can delete laboratories
        this._requireOrg2(ctx);

        const exists =
            await this.RecordExists(ctx, laboratoryID);

        if (!exists) {

            throw new Error(
                `Laboratory ${laboratoryID} does not exist`
            );
        }

        await ctx.stub.deleteState(laboratoryID);

        return `Laboratory ${laboratoryID} deleted successfully`;
    }


    async GetAllLaboratories(ctx) {

        return await this.GetByDocType(
            ctx,
            "Laboratory"
        );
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

        const exists =
            await this.RecordExists(ctx, productID);

        if (exists) {

            throw new Error(
                `Product ${productID} already exists`
            );
        }

        // Verify producer exists
        const producerExists =
            await this.RecordExists(ctx, producerID);

        if (!producerExists) {

            throw new Error(
                `Producer ${producerID} does not exist`
            );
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
            Buffer.from(
                stringify(
                    sortKeysRecursive(product)
                )
            )
        );

        return JSON.stringify(product);
    }


    async ReadProduct(ctx, productID) {

        const productJSON =
            await ctx.stub.getState(productID);

        if (!productJSON || productJSON.length === 0) {

            throw new Error(
                `Product ${productID} does not exist`
            );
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

        const exists =
            await this.RecordExists(ctx, productID);

        if (!exists) {

            throw new Error(
                `Product ${productID} does not exist`
            );
        }

        const productJSON =
            await this.ReadProduct(
                ctx,
                productID
            );

        const product =
            JSON.parse(productJSON);

        product.ProductName =
            productName;

        product.Category =
            category;

        product.ProducerID =
            producerID;

        product.FarmLocation =
            farmLocation;

        product.HarvestDate =
            harvestDate;

        await ctx.stub.putState(
            productID,
            Buffer.from(
                stringify(
                    sortKeysRecursive(product)
                )
            )
        );

        return JSON.stringify(product);
    }


    async DeleteProduct(ctx, productID) {

        // Only Org1 (Producer) can delete products
        this._requireOrg1(ctx);

        const exists =
            await this.RecordExists(ctx, productID);

        if (!exists) {

            throw new Error(
                `Product ${productID} does not exist`
            );
        }

        await ctx.stub.deleteState(productID);

        return `Product ${productID} deleted successfully`;
    }


    async GetAllProducts(ctx) {

        return await this.GetByDocType(
            ctx,
            "Product"
        );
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

        const productJSON =
            await this.ReadProduct(
                ctx,
                productID
            );

        const product =
            JSON.parse(productJSON);

        const laboratoryExists =
            await this.RecordExists(
                ctx,
                laboratoryID
            );

        if (!laboratoryExists) {

            throw new Error(
                `Laboratory ${laboratoryID} does not exist`
            );
        }

        product.LaboratoryID =
            laboratoryID;

        product.TestResult =
            testResult;

        await ctx.stub.putState(
            productID,
            Buffer.from(
                stringify(
                    sortKeysRecursive(product)
                )
            )
        );

        return JSON.stringify(product);
    }


    async ApproveCertification(
        ctx,
        productID,
        certificationDate
    ) {

        // Only Org1 can approve certification
        this._requireOrg1(ctx);

        const productJSON =
            await this.ReadProduct(
                ctx,
                productID
            );

        const product =
            JSON.parse(productJSON);

        product.OrganicStatus =
            "Certified";

        product.CertificationDate =
            certificationDate;

        await ctx.stub.putState(
            productID,
            Buffer.from(
                stringify(
                    sortKeysRecursive(product)
                )
            )
        );

        return JSON.stringify(product);
    }


    async RejectCertification(
        ctx,
        productID,
        certificationDate
    ) {

        // Only Org1 can reject certification
        this._requireOrg1(ctx);

        const productJSON =
            await this.ReadProduct(
                ctx,
                productID
            );

        const product =
            JSON.parse(productJSON);

        product.OrganicStatus =
            "Rejected";

        product.CertificationDate =
            certificationDate;

        await ctx.stub.putState(
            productID,
            Buffer.from(
                stringify(
                    sortKeysRecursive(product)
                )
            )
        );

        return JSON.stringify(product);
    }


    // ============================================================
    // IMMUTABLE PRODUCT VERIFICATION HISTORY
    // ============================================================

    async RecordVerification(
        ctx,
        productID,
        productName,
        category,
        producerID,
        farmLocation,
        harvestDate,
        laboratoryID,
        testResult,
        decision,
        remarks,
        verificationDate,
        labReportHash
    ) {

        // Only Org2 (Laboratory) can record verification
        this._requireOrg2(ctx);

        // ========================================================
        // VALIDATE DECISION
        // ========================================================

        if (
            decision !== "Certified" &&
            decision !== "Rejected"
        ) {

            throw new Error(
                "Decision must be Certified or Rejected"
            );
        }

        // ========================================================
        // VALIDATE LAB REPORT HASH
        // ========================================================

        if (
            !labReportHash ||
            labReportHash.trim() === ""
        ) {

            throw new Error(
            "Laboratory report hash is required"
            );
        }

        // ========================================================
        // PRODUCT MUST NOT ALREADY EXIST
        // ========================================================

        const productExists =
            await this.RecordExists(
                ctx,
                productID
            );

        if (productExists) {

            throw new Error(
                `Product ${productID} already exists on the blockchain`
            );
        }

        // ========================================================
        // VERIFY PRODUCER EXISTS
        // ========================================================

        const producerExists =
            await this.RecordExists(
                ctx,
                producerID
            );

        if (!producerExists) {

            throw new Error(
                `Producer ${producerID} does not exist`
            );
        }

        // ========================================================
        // VERIFY LABORATORY EXISTS
        // ========================================================

        const laboratoryExists =
            await this.RecordExists(
                ctx,
                laboratoryID
            );

        if (!laboratoryExists) {

            throw new Error(
                `Laboratory ${laboratoryID} does not exist`
            );
        }

        // ========================================================
        // CREATE PRODUCT ON FABRIC
        // ========================================================

        const product = {

            DocType: "Product",

            ProductID: productID,

            ProductName: productName,

            Category: category,

            ProducerID: producerID,

            FarmLocation: farmLocation,

            HarvestDate: harvestDate,

            OrganicStatus: decision,

            LaboratoryID: laboratoryID,

            TestResult: testResult,

            CertificationDate: verificationDate,

            // SHA-256 hash of the PDF report
            LabReportHash: labReportHash,

            QRCode: productID

        };

        await ctx.stub.putState(
            productID,
            Buffer.from(
                stringify(
                    sortKeysRecursive(product)
                )
            )
        );

        // ========================================================
        // CREATE IMMUTABLE VERIFICATION RECORD
        // ========================================================

        const verificationID =
            `${productID}-VER-001`;

        const verification = {

            DocType: "ProductVerification",

            VerificationID:
                verificationID,

            ProductID:
                productID,

            LaboratoryID:
                laboratoryID,

            TestResult:
                testResult,

            Decision:
                decision,

            Remarks:
                remarks,

            VerificationDate:
                verificationDate,

            // SHA-256 hash of the PDF report
            LabReportHash:
                labReportHash

        };

        await ctx.stub.putState(
            verificationID,
            Buffer.from(
                stringify(
                    sortKeysRecursive(verification)
                )
            )
        );

        // ========================================================
        // RETURN PRODUCT + VERIFICATION
        // ========================================================

        return JSON.stringify({

            Product:
                product,

            Verification:
                verification

        });
    }


    // ============================================================
    // CONSUMER TRACEABILITY MODULE
    // ============================================================

    async TraceProduct(ctx, productID) {

        const productJSON =
            await this.ReadProduct(
                ctx,
                productID
            );

        const product =
            JSON.parse(productJSON);

        const producerJSON =
            await this.ReadProducer(
                ctx,
                product.ProducerID
            );

        const producer =
            JSON.parse(producerJSON);

        let laboratory = null;

        if (
            product.LaboratoryID !== ""
        ) {

            const labJSON =
                await this.ReadLaboratory(
                    ctx,
                    product.LaboratoryID
                );

            laboratory =
                JSON.parse(labJSON);
        }

        const traceability = {

            Producer:
                producer,

            Product:
                product,

            Laboratory:
                laboratory

        };

        return JSON.stringify(
            traceability
        );
    }


    async VerifyQRCode(ctx, qrCode) {

        return await this.TraceProduct(
            ctx,
            qrCode
        );
    }


    // ============================================================
    // COMMON QUERY FUNCTION
    // ============================================================

    async GetByDocType(ctx, docType) {

        const results = [];

        const iterator =
            await ctx.stub.getStateByRange(
                '',
                ''
            );

        try {

            let result =
                await iterator.next();

            while (!result.done) {

                const value =
                    result.value.value.toString(
                        'utf8'
                    );

                try {

                    const record =
                        JSON.parse(value);

                    if (
                        record.DocType === docType
                    ) {

                        results.push(record);
                    }

                }
                catch (err) {

                    console.log(err);
                }

                result =
                    await iterator.next();
            }

        }
        finally {

            await iterator.close();
        }

        return JSON.stringify(
            results
        );
    }


    // ============================================================
    // GET PRODUCT VERIFICATION HISTORY
    // ============================================================

    async GetProductVerificationHistory(
        ctx,
        productID
    ) {

        const results = [];

        const iterator =
            await ctx.stub.getStateByRange(
                '',
                ''
            );

        try {

            let result =
                await iterator.next();

            while (!result.done) {

                const value =
                    result.value.value.toString(
                        'utf8'
                    );

                try {

                    const record =
                        JSON.parse(value);

                    if (
                        record.DocType ===
                            "ProductVerification"
                        &&
                        record.ProductID ===
                            productID
                    ) {

                        results.push(record);
                    }

                }
                catch (err) {

                    console.log(
                        "Skipping invalid ledger record:",
                        err
                    );
                }

                result =
                    await iterator.next();
            }

        }
        finally {

            await iterator.close();
        }

        return JSON.stringify(
            results
        );
    }

    // ============================================================
    // RECORD CONSUMER FEEDBACK
    // ============================================================
    async RecordConsumerFeedback(ctx, feedbackID, productID, feedbackHash) {
        this._requireOrg2(ctx);

        if (
            !/^[a-f0-9]{24}$/.test(feedbackID) ||
            !/^[a-f0-9]{24}$/.test(productID) ||
            !/^[a-f0-9]{64}$/.test(feedbackHash)
        ) {
            throw new Error('Invalid feedback ID, product ID, or SHA-256 hash.');
        }

        const key = ctx.stub.createCompositeKey('ConsumerFeedback', [feedbackID]);
        const existingBytes = await ctx.stub.getState(key);

        if (existingBytes.length > 0) {
            const existing = JSON.parse(Buffer.from(existingBytes).toString('utf8'));

            if (
                existing.ProductID !== productID ||
                existing.FeedbackHash !== feedbackHash
            ) {
                throw new Error('Feedback ID already belongs to a different submission.');
            }

            return JSON.stringify(existing);
        }

        const productBytes = await ctx.stub.getState(productID);

        if (productBytes.length === 0) {
            throw new Error('Product does not exist on the ledger.');
        }

        const product = JSON.parse(Buffer.from(productBytes).toString('utf8'));

        if (product.DocType !== 'Product' || product.OrganicStatus !== 'Certified') {
            throw new Error('Only certified products can receive feedback.');
        }

        const feedback = {
            DocType: 'ConsumerFeedback',
            FeedbackID: feedbackID,
            ProductID: productID,
            FeedbackHash: feedbackHash,
            TransactionID: ctx.stub.getTxID()
        };

        await ctx.stub.putState(
            key,
            Buffer.from(stringify(sortKeysRecursive(feedback)))
        );

        return JSON.stringify(feedback);
    }

// ============================================================
// READ CONSUMER FEEDBACK
// ============================================================
async ReadConsumerFeedback(ctx, feedbackID) {
    this._requireOrg2(ctx);

    if (!/^[a-f0-9]{24}$/.test(feedbackID)) {
        throw new Error('Invalid feedback ID.');
    }

    const key = ctx.stub.createCompositeKey(
        'ConsumerFeedback',
        [feedbackID]
    );

    const feedbackBytes = await ctx.stub.getState(key);

    if (!feedbackBytes || feedbackBytes.length === 0) {
        throw new Error('Consumer feedback record does not exist on the ledger.');
    }

    const feedback = JSON.parse(
        Buffer.from(feedbackBytes).toString('utf8')
    );

    if (feedback.DocType !== 'ConsumerFeedback') {
        throw new Error('Invalid consumer feedback record.');
    }

    return JSON.stringify(feedback);
}


    // ============================================================
    // UTILITY FUNCTIONS
    // ============================================================

    async RecordExists(ctx, id) {

        const data =
            await ctx.stub.getState(id);

        return data && data.length > 0;
    }

}


module.exports = AgriChain;

