CREATE DATABASE IF NOT EXISTS pc_builder;
USE pc_builder;

-- ===== USERS =====
CREATE TABLE IF NOT EXISTS users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    salutation VARCHAR(10),
    country VARCHAR(50),
    role ENUM('customer', 'admin') NOT NULL DEFAULT 'customer',
    created_at DATETIME DEFAULT NOW()
);

-- ===== CATALOGUE =====
CREATE TABLE IF NOT EXISTS categories (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    slug VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS products (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_id INT UNSIGNED NOT NULL,
    name VARCHAR(255) NOT NULL,
    brand VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    imageUrl VARCHAR(255),
    description TEXT,
    created_at DATETIME DEFAULT NOW(),
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

-- ===== SPEC TABLES =====
CREATE TABLE IF NOT EXISTS cpu_specs (
    product_id INT UNSIGNED PRIMARY KEY,
    socket VARCHAR(20) NOT NULL,
    cores INT NOT NULL,
    threads INT NOT NULL,
    base_clock_ghz DECIMAL(3,1),
    boost_clock_ghz DECIMAL(3,1),
    tdp_w INT NOT NULL,
    has_integrated_graphics BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS motherboard_specs (
    product_id INT UNSIGNED PRIMARY KEY,
    socket VARCHAR(20) NOT NULL,
    chipset VARCHAR(20) NOT NULL,
    form_factor ENUM('ATX', 'Micro-ATX', 'Mini-ITX') NOT NULL,
    ram_type ENUM('DDR4', 'DDR5') NOT NULL,
    ram_slots INT NOT NULL,
    max_ram_gb INT NOT NULL,
    m2_slots INT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS ram_specs (
    product_id INT UNSIGNED PRIMARY KEY,
    ram_type ENUM('DDR4', 'DDR5') NOT NULL,
    capacity_gb INT NOT NULL,
    modules INT NOT NULL,
    speed_mhz INT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS gpu_specs (
    product_id INT UNSIGNED PRIMARY KEY,
    chipset VARCHAR(50) NOT NULL,
    vram_gb INT NOT NULL,
    length_mm INT NOT NULL,
    tdp_w INT NOT NULL,
    recommended_psu_w INT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS storage_specs (
    product_id INT UNSIGNED PRIMARY KEY,
    type ENUM('NVMe SSD', 'SATA SSD', 'HDD') NOT NULL,
    capacity_gb INT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS psu_specs (
    product_id INT UNSIGNED PRIMARY KEY,
    wattage INT NOT NULL,
    efficiency VARCHAR(20) NOT NULL,
    modular ENUM('Full', 'Semi', 'None') NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS case_specs (
    product_id INT UNSIGNED PRIMARY KEY,
    max_form_factor ENUM('ATX', 'Micro-ATX', 'Mini-ITX') NOT NULL,
    max_gpu_length_mm INT NOT NULL,
    max_cooler_height_mm INT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS cooler_specs (
    product_id INT UNSIGNED PRIMARY KEY,
    type ENUM('Air', 'AIO') NOT NULL,
    height_mm INT,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS cooler_sockets (
    product_id INT UNSIGNED NOT NULL,
    socket VARCHAR(20) NOT NULL,
    PRIMARY KEY (product_id, socket),
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- ===== BUILDS =====
CREATE TABLE IF NOT EXISTS builds (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    name VARCHAR(100) NOT NULL,
    created_at DATETIME DEFAULT NOW(),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS build_items (
    build_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    PRIMARY KEY (build_id, product_id),
    FOREIGN KEY (build_id) REFERENCES builds(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- ===== CART & ORDERS =====
CREATE TABLE IF NOT EXISTS cart_items (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE TABLE IF NOT EXISTS orders (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    status ENUM('pending', 'completed', 'cancelled', 'shipping', 'processing') DEFAULT 'pending',
    checkout_session_id VARCHAR(255),
    created_at DATETIME DEFAULT NOW(),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS order_items (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id)
);