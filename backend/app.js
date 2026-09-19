'use strict';

require('dotenv').config();

const express = require('express');
const cors = require('cors');

const connectDB = require('./config/db');

const producerRoutes = require('./routes/producerRoutes');
const productRoutes = require('./routes/productRoutes');
const adminRoutes = require('./routes/adminRoutes');
const laboratoryRoutes = require('./routes/laboratoryRoutes');

const app = express();

// ======================
// DATABASE
// ======================
connectDB();

// ======================
// MIDDLEWARE
// ======================
app.use(cors());
app.use(express.json());

// ======================
// DEBUG
// ======================
app.use((req, res, next) => {
    console.log(`[${req.method}] ${req.url}`);
    next();
});

// ======================
// HOME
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
//app.use("/api/auth", authRoutes);
app.use('/producer', producerRoutes);
app.use('/product', productRoutes);
app.use('/admin', adminRoutes);
app.use('/laboratory', laboratoryRoutes);

// Future modules
// app.use('/consumer', require('./routes/consumerRoutes'));

// ======================
// START SERVER
// ======================
const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
    console.log('====================================');
    console.log('AgriChain Backend Started');
    console.log(`Server running at http://localhost:${PORT}`);
    console.log('====================================');
});