const pool = require('../db/database');

// filters: { category, search, minPrice, maxPrice } (all optional)
async function getAllProducts(filters = {}) {
    const conditions = [];
    const params = [];

    if (filters.category) {
        conditions.push('c.slug = ?');
        params.push(filters.category);
    }
    if (filters.search) {
        conditions.push('(p.name LIKE ? OR p.brand LIKE ?)');
        params.push(`%${filters.search}%`, `%${filters.search}%`);
    }
    if (filters.minPrice !== undefined) {
        conditions.push('p.price >= ?');
        params.push(filters.minPrice);
    }
    if (filters.maxPrice !== undefined) {
        conditions.push('p.price <= ?');
        params.push(filters.maxPrice);
    }

    let sql = `SELECT p.id, p.name, p.brand,
                      CAST(p.price AS DOUBLE) AS price,
                      p.stock, p.imageUrl, p.description,
                      c.name AS category, c.slug AS categorySlug
               FROM products p
               JOIN categories c ON p.category_id = c.id`;
    if (conditions.length > 0) {
        sql += ' WHERE ' + conditions.join(' AND ');
    }
    sql += ' ORDER BY c.id, p.name';

    const [rows] = await pool.execute(sql, params);
    return rows;
}

async function getProductById(id) {
    const [rows] = await pool.execute(
        `SELECT p.id, p.name, p.brand,
                CAST(p.price AS DOUBLE) AS price,
                p.stock, p.imageUrl, p.description,
                c.name AS category, c.slug AS categorySlug
         FROM products p
         JOIN categories c ON p.category_id = c.id
         WHERE p.id = ?`,
        [id]
    );
    return rows[0];
}

// specTable comes from config/specFields.js, never from the user
async function getSpecs(specTable, productId) {
    const [rows] = await pool.execute(
        `SELECT * FROM ${specTable} WHERE product_id = ?`, [productId]
    );
    return rows[0];
}

async function getCoolerSockets(productId) {
    const [rows] = await pool.execute(
        'SELECT socket FROM cooler_sockets WHERE product_id = ? ORDER BY socket', [productId]
    );
    return rows.map(r => r.socket);
}

async function getCategories() {
    const [rows] = await pool.execute('SELECT * FROM categories ORDER BY id');
    return rows;
}

async function getCategoryBySlug(slug) {
    const [rows] = await pool.execute('SELECT * FROM categories WHERE slug = ?', [slug]);
    return rows[0];
}

async function createProduct(product, specTable, specs, sockets = []) {
    const connection = await pool.getConnection();
    try {
        await connection.beginTransaction();

        const [result] = await connection.execute(
            `INSERT INTO products (category_id, name, brand, price, stock, imageUrl, description)
             VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [product.categoryId, product.name, product.brand, product.price,
             product.stock, product.imageUrl, product.description]
        );
        const newProductId = result.insertId;

        const columns = Object.keys(specs);
        await connection.execute(
            `INSERT INTO ${specTable} (product_id, ${columns.join(', ')})
             VALUES (?, ${columns.map(() => '?').join(', ')})`,
            [newProductId, ...Object.values(specs)]
        );

        for (const socket of sockets) {
            await connection.execute(
                'INSERT INTO cooler_sockets (product_id, socket) VALUES (?, ?)',
                [newProductId, socket]
            );
        }

        await connection.commit();
        return newProductId;
    } catch (e) {
        await connection.rollback();
        throw e;
    } finally {
        connection.release();
    }
}

// sockets: an array for coolers, null for every other category
async function updateProduct(id, product, specTable, specs, sockets = null) {
    const connection = await pool.getConnection();
    try {
        await connection.beginTransaction();

        await connection.execute(
            `UPDATE products
             SET name = ?, brand = ?, price = ?, stock = ?, imageUrl = ?, description = ?
             WHERE id = ?`,
            [product.name, product.brand, product.price, product.stock,
             product.imageUrl, product.description, id]
        );

        const columns = Object.keys(specs);
        await connection.execute(
            `UPDATE ${specTable}
             SET ${columns.map(col => `${col} = ?`).join(', ')}
             WHERE product_id = ?`,
            [...Object.values(specs), id]
        );

        if (sockets !== null) {
            // simplest way to update a list: delete the old rows, insert the new ones
            await connection.execute('DELETE FROM cooler_sockets WHERE product_id = ?', [id]);
            for (const socket of sockets) {
                await connection.execute(
                    'INSERT INTO cooler_sockets (product_id, socket) VALUES (?, ?)',
                    [id, socket]
                );
            }
        }

        await connection.commit();
    } catch (e) {
        await connection.rollback();
        throw e;
    } finally {
        connection.release();
    }
}

async function deleteProduct(id) {
    await pool.execute('DELETE FROM products WHERE id = ?', [id]);
}

module.exports = {
    getAllProducts,
    getProductById,
    getSpecs,
    getCoolerSockets,
    getCategories,
    getCategoryBySlug,
    createProduct,
    updateProduct,
    deleteProduct
};