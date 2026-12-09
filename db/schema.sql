DROP DATABASE IF EXISTS pc_builder;
CREATE DATABASE pc_builder;
USE pc_builder;

-- ========== USERS ==========
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('customer', 'admin') NOT NULL DEFAULT 'customer',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ========== CATALOGUE ==========
CREATE TABLE categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  slug VARCHAR(50) NOT NULL UNIQUE   -- 'cpu', 'motherboard', etc. (used in URLs)
);

CREATE TABLE products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category_id INT NOT NULL,
  name VARCHAR(150) NOT NULL,
  brand VARCHAR(50) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  image_url VARCHAR(500),
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id)
);

-- ========== SPEC TABLES (one row per product, product_id is the PK) ==========
CREATE TABLE cpu_specs (
  product_id INT PRIMARY KEY,
  socket VARCHAR(20) NOT NULL,            -- 'AM5', 'LGA1700'
  cores INT NOT NULL,
  threads INT NOT NULL,
  base_clock_ghz DECIMAL(3,1),
  boost_clock_ghz DECIMAL(3,1),
  tdp_w INT NOT NULL,
  has_integrated_graphics BOOLEAN NOT NULL DEFAULT FALSE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE motherboard_specs (
  product_id INT PRIMARY KEY,
  socket VARCHAR(20) NOT NULL,
  chipset VARCHAR(20) NOT NULL,
  form_factor ENUM('ATX', 'Micro-ATX', 'Mini-ITX') NOT NULL,
  ram_type ENUM('DDR4', 'DDR5') NOT NULL,
  ram_slots INT NOT NULL,
  max_ram_gb INT NOT NULL,
  m2_slots INT NOT NULL,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE ram_specs (
  product_id INT PRIMARY KEY,
  ram_type ENUM('DDR4', 'DDR5') NOT NULL,
  capacity_gb INT NOT NULL,               -- total kit size
  modules INT NOT NULL,                   -- sticks in the kit
  speed_mhz INT NOT NULL,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE gpu_specs (
  product_id INT PRIMARY KEY,
  chipset VARCHAR(50) NOT NULL,           -- 'GeForce RTX 5070'
  vram_gb INT NOT NULL,
  length_mm INT NOT NULL,
  tdp_w INT NOT NULL,
  recommended_psu_w INT NOT NULL,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE storage_specs (
  product_id INT PRIMARY KEY,
  type ENUM('NVMe SSD', 'SATA SSD', 'HDD') NOT NULL,
  capacity_gb INT NOT NULL,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE psu_specs (
  product_id INT PRIMARY KEY,
  wattage INT NOT NULL,
  efficiency VARCHAR(20) NOT NULL,        -- '80+ Gold'
  modular ENUM('Full', 'Semi', 'None') NOT NULL,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE case_specs (
  product_id INT PRIMARY KEY,
  max_form_factor ENUM('ATX', 'Micro-ATX', 'Mini-ITX') NOT NULL,  -- biggest board it fits
  max_gpu_length_mm INT NOT NULL,
  max_cooler_height_mm INT NOT NULL,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE cooler_specs (
  product_id INT PRIMARY KEY,
  type ENUM('Air', 'AIO') NOT NULL,
  height_mm INT,                          -- air coolers only
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- a cooler supports many sockets -> separate table (many-to-many)
CREATE TABLE cooler_sockets (
  product_id INT NOT NULL,
  socket VARCHAR(20) NOT NULL,
  PRIMARY KEY (product_id, socket),
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- ========== BUILDS ==========
CREATE TABLE builds (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  name VARCHAR(100) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE build_items (
  build_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  PRIMARY KEY (build_id, product_id),
  FOREIGN KEY (build_id) REFERENCES builds(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);

-- ========== CART & ORDERS ==========
CREATE TABLE cart_items (
  user_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  PRIMARY KEY (user_id, product_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE TABLE orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  total DECIMAL(10,2) NOT NULL,
  status ENUM('pending', 'paid', 'cancelled') NOT NULL DEFAULT 'pending',
  stripe_session_id VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE order_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,      -- price at time of purchase
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);