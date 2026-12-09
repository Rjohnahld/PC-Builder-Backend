const productData = require('../data/productData');
const specFields = require('../config/specFields');

// ---------- helpers ----------
function readField(field, formData) {
    if (field.type === 'checkbox') return formData[field.name] ? 1 : 0;
    const value = formData[field.name];
    return value === '' || value === undefined ? null : value;
}

function buildProductFields(formData) {
    return {
        name: formData.name,
        brand: formData.brand,
        price: formData.price,
        stock: formData.stock,
        imageUrl: formData.imageUrl || null,
        description: formData.description || null
    };
}

function buildSpecs(config, formData) {
    const specs = {};
    for (const field of config.fields) {
        specs[field.name] = readField(field, formData);
    }
    return specs;
}

function parseSockets(text) {
    return (text || '').split(',').map(s => s.trim()).filter(Boolean);
}

// turn "300" into 300; ignore empty values and non-numbers
function toNumberOrUndefined(value) {
    if (value === undefined || value === '') return undefined;
    const n = Number(value);
    return Number.isNaN(n) ? undefined : n;
}

// ---------- read ----------
async function getAllProducts(query = {}) {
    return await productData.getAllProducts({
        category: query.category || undefined,
        search: query.search ? query.search.trim() : undefined,
        minPrice: toNumberOrUndefined(query.minPrice),
        maxPrice: toNumberOrUndefined(query.maxPrice)
    });
}

// product + product.specs (+ specs.sockets for coolers)
async function getProductById(id) {
    const product = await productData.getProductById(id);
    if (!product) return null;

    const config = specFields[product.categorySlug];
    const specs = (await productData.getSpecs(config.table, product.id)) || {};
    delete specs.product_id;

    // MySQL BOOLEAN comes back as 1/0, turn it into true/false
    for (const field of config.fields) {
        if (field.type === 'checkbox') specs[field.name] = Boolean(specs[field.name]);
    }

    if (product.categorySlug === 'cooler') {
        specs.sockets = await productData.getCoolerSockets(product.id);
    }

    product.specs = specs;
    return product;
}

async function getCategories() {
    return await productData.getCategories();
}

// ---------- write ----------
async function createProduct(categorySlug, formData) {
    const config = specFields[categorySlug];
    const category = await productData.getCategoryBySlug(categorySlug);
    if (!config || !category) {
        throw new Error('Invalid category');
    }

    const sockets = categorySlug === 'cooler' ? parseSockets(formData.sockets) : [];

    return await productData.createProduct(
        { categoryId: category.id, ...buildProductFields(formData) },
        config.table,
        buildSpecs(config, formData),
        sockets
    );
}

async function updateProduct(id, formData) {
    const existing = await productData.getProductById(id);
    if (!existing) {
        throw new Error('Product not found');
    }

    // category can't change, so use the product's current one
    const config = specFields[existing.categorySlug];
    const sockets = existing.categorySlug === 'cooler' ? parseSockets(formData.sockets) : null;

    await productData.updateProduct(
        id,
        buildProductFields(formData),
        config.table,
        buildSpecs(config, formData),
        sockets
    );
}

async function deleteProduct(id) {
    try {
        await productData.deleteProduct(id);
    } catch (e) {
        if (e.code === 'ER_ROW_IS_REFERENCED_2') {
            throw new Error('This product is in an order, build or cart. Set its stock to 0 instead.');
        }
        throw e;
    }
}

module.exports = {
    getAllProducts,
    getProductById,
    getCategories,
    createProduct,
    updateProduct,
    deleteProduct
};