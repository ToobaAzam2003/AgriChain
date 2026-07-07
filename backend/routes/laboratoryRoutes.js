const express = require('express');

const router = express.Router();

router.get('/', (req, res) => {
    res.json({
        message: 'Laboratory API Working'
    });
});

module.exports = router;