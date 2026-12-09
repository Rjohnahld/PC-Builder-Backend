const express = require('express');
const router = express.Router();
const productServices = require('../services/productServices');
const specFields = require('../config/specFields');

function getFormFields(categorySlug) {
    const config = specFields[categorySlug];
    return [...config.fields, ...(config.extraFields || [])];
}

// LIST
router.get('/products', async function (req, res) {
    try {
        const category = req.query.category || '';
        const products = await productServices.getAllProducts({ category });
        const categories = await productServices.getCategories();
        res.render('admin/products/index', { products, categories, selected: category });
    } catch (e) {
        console.error(e);
        res.status(500).send('Error loading products');
    }
});

// NEW form
router.get('/products/new', async function (req, res) {
    try {
        const categories = await productServices.getCategories();
        const { category } = req.query;

        if (!category || !specFields[category]) {
            return res.render('admin/products/choose-category', { categories });
        }

        res.render('admin/products/new', {
            category,
            categoryName: categories.find(c => c.slug === category).name,
            fields: getFormFields(category),
            product: { specs: {} } // empty, so the shared form has nothing to pre-fill
        });
    } catch (e) {
        console.error(e);
        res.status(500).send('Error loading form');
    }
});

// CREATE
router.post('/products', async function (req, res) {
    try {
        await productServices.createProduct(req.body.category_slug, req.body);
        res.redirect('/admin/products');
    } catch (e) {
        console.error(e);
        res.status(400).send(e.message);
    }
});

// EDIT form
router.get('/products/:id/edit', async function (req, res) {
    try {
        const product = await productServices.getProductById(req.params.id);
        if (!product) {
            return res.status(404).send('Product not found');
        }
        res.render('admin/products/edit', {
            product,
            categoryName: product.category,
            fields: getFormFields(product.categorySlug)
        });
    } catch (e) {
        console.error(e);
        res.status(500).send('Error loading product');
    }
});

// UPDATE
router.post('/products/:id/edit', async function (req, res) {
    try {
        await productServices.updateProduct(req.params.id, req.body);
        res.redirect('/admin/products');
    } catch (e) {
        console.error(e);
        res.status(400).send(e.message);
    }
});

// DELETE
router.post('/products/:id/delete', async function (req, res) {
    try {
        await productServices.deleteProduct(req.params.id);
        res.redirect('/admin/products');
    } catch (e) {
        res.status(400).send(e.message);
    }
});

module.exports = router;