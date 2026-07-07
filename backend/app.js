'use strict';

require('dotenv').config();

const express = require('express');
const cors = require('cors');

const app = express();

// ======================
// MIDDLEWARE
// ======================
app.use(cors());
app.use(express.json());

// ======================
// DEBUG MIDDLEWARE
// ======================
app.use((req, res, next) => {
    console.log(`[${req.method}] ${req.url}`);
    next();
});

// ======================
// HOME ROUTE
// ======================
app.get('/', (req, res) => {
    res.json({
        success: true,
        message: 'Welcome to AgriChain Backend API',
        version: '1.0',
        status: 'Running'
    });
});

// ======================
// ROUTES
// ======================
const producerRoutes = require('./routes/producerRoutes');

app.use('/producer', producerRoutes);

// (keep others commented for now to avoid errors)
// app.use('/product', require('./routes/productRoutes'));
// app.use('/laboratory', require('./routes/laboratoryRoutes'));
// app.use('/admin', require('./routes/adminRoutes'));
// app.use('/consumer', require('./routes/consumerRoutes'));

// ======================
// START SERVER
// ======================
const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
    console.log('====================================');
    console.log(' AgriChain Backend Started');
    console.log(` Server: http://localhost:${PORT}`);
    console.log('====================================');
});