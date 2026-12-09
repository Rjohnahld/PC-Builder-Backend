const express = require('express');
const router = express.Router();
const productServices = require('../services/productServices');

router.get('/', async function (req, res) {
    try {
        const products = await productServices.getAllProducts(req.query);
        res.json(products);
    } catch (e) {
        console.error(e);
        res.status(500).json({ error: e.message });
    }
});

router.get('/categories', async function (req, res) {
    try {
        const categories = await productServices.getCategories();
        res.json(categories);
    } catch (e) {
        console.error(e);
        res.status(500).json({ error: e.message });
    }
});

router.get('/:id', async function (req, res) {
    try {
        if (!/^\d+$/.test(req.params.id)) {
            return res.status(404).json({ message: 'Product not found' });
        }
        const product = await productServices.getProductById(req.params.id);
        if (!product) {
            return res.status(404).json({ message: 'Product not found' });
        }
        res.json({ product });
    } catch (e) {
        console.error(e);
        res.status(500).json({ error: e.message });
    }
});

module.exports = router;