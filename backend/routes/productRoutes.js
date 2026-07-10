const express = require("express");
const router = express.Router();

const productController = require("../controllers/productController");

router.post("/register", productController.registerProduct);
router.get("/", productController.getAllProducts);
router.get("/trace/:id", productController.traceProduct);
router.get("/:id", productController.getProductById);
router.put("/:id", productController.updateProduct);
router.delete("/:id", productController.deleteProduct);

module.exports = router;