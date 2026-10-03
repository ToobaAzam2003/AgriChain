const mongoose = require('mongoose');
require('dotenv').config();

async function clearDatabase() {
    try {
        await mongoose.connect(process.env.MONGO_URI);

        console.log('MongoDB connected.');

        const db = mongoose.connection.db;

        console.log('Database:', db.databaseName);

        const collections = await db.listCollections().toArray();

        console.log('Collections found:');

        for (const collection of collections) {
            console.log('-', collection.name);
        }

        await db.dropDatabase();

        console.log('MongoDB test database cleared successfully.');

        await mongoose.disconnect();

    } catch (error) {
        console.error('MongoDB cleanup failed:');
        console.error(error);
        process.exit(1);
    }
}

clearDatabase();
