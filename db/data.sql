USE pc_builder;

INSERT INTO categories (id, name, slug) VALUES
(1, 'CPU', 'cpu'),
(2, 'Motherboard', 'motherboard'),
(3, 'Memory', 'ram'),
(4, 'Graphics Card', 'gpu'),
(5, 'Storage', 'storage'),
(6, 'Power Supply', 'psu'),
(7, 'Case', 'case'),
(8, 'CPU Cooler', 'cooler');

INSERT INTO products (id, category_id, name, brand, price, stock) VALUES
-- CPUs
(1, 1, 'Ryzen 7 7800X3D', 'AMD', 599.00, 10),
(2, 1, 'Ryzen 5 7600', 'AMD', 279.00, 15),
(3, 1, 'Core i5-13400F', 'Intel', 259.00, 12),
-- Motherboards
(4, 2, 'MAG B650 Tomahawk WiFi', 'MSI', 329.00, 8),
(5, 2, 'TUF Gaming B650M-Plus WiFi', 'ASUS', 259.00, 10),
(6, 2, 'PRO B760M-A DDR4', 'MSI', 159.00, 10),
-- RAM
(7, 3, 'Vengeance 32GB (2x16GB) DDR5-6000', 'Corsair', 189.00, 20),
(8, 3, 'Fury Beast 16GB (2x8GB) DDR4-3200', 'Kingston', 69.00, 20),
-- GPUs
(9, 4, 'GeForce RTX 5070 Windforce OC', 'Gigabyte', 869.00, 6),
(10, 4, 'Radeon RX 9070 XT Pulse', 'Sapphire', 999.00, 5),
-- Storage
(11, 5, '990 Pro 1TB', 'Samsung', 159.00, 25),
(12, 5, 'P3 Plus 2TB', 'Crucial', 179.00, 25),
-- PSUs
(13, 6, 'RM750e', 'Corsair', 139.00, 15),
(14, 6, 'MWE 650 Bronze V2', 'Cooler Master', 79.00, 15),
-- Cases
(15, 7, 'Lancool 216', 'Lian Li', 139.00, 10),
(16, 7, 'MasterBox Q300L', 'Cooler Master', 79.00, 10),
-- Coolers
(17, 8, 'Peerless Assassin 120 SE', 'Thermalright', 49.00, 30),
(18, 8, 'Liquid Freezer III 240', 'Arctic', 129.00, 10);

INSERT INTO cpu_specs (product_id, socket, cores, threads, base_clock_ghz, boost_clock_ghz, tdp_w, has_integrated_graphics) VALUES
(1, 'AM5', 8, 16, 4.2, 5.0, 120, TRUE),
(2, 'AM5', 6, 12, 3.8, 5.1, 65, TRUE),
(3, 'LGA1700', 10, 16, 2.5, 4.6, 65, FALSE);

INSERT INTO motherboard_specs (product_id, socket, chipset, form_factor, ram_type, ram_slots, max_ram_gb, m2_slots) VALUES
(4, 'AM5', 'B650', 'ATX', 'DDR5', 4, 192, 3),
(5, 'AM5', 'B650', 'Micro-ATX', 'DDR5', 4, 192, 2),
(6, 'LGA1700', 'B760', 'Micro-ATX', 'DDR4', 4, 128, 2);

INSERT INTO ram_specs (product_id, ram_type, capacity_gb, modules, speed_mhz) VALUES
(7, 'DDR5', 32, 2, 6000),
(8, 'DDR4', 16, 2, 3200);

INSERT INTO gpu_specs (product_id, chipset, vram_gb, length_mm, tdp_w, recommended_psu_w) VALUES
(9, 'GeForce RTX 5070', 12, 261, 250, 650),
(10, 'Radeon RX 9070 XT', 16, 313, 304, 750);

INSERT INTO storage_specs (product_id, type, capacity_gb) VALUES
(11, 'NVMe SSD', 1000),
(12, 'NVMe SSD', 2000);

INSERT INTO psu_specs (product_id, wattage, efficiency, modular) VALUES
(13, 750, '80+ Gold', 'Full'),
(14, 650, '80+ Bronze', 'None');

INSERT INTO case_specs (product_id, max_form_factor, max_gpu_length_mm, max_cooler_height_mm) VALUES
(15, 'ATX', 392, 180),
(16, 'Micro-ATX', 360, 159);

INSERT INTO cooler_specs (product_id, type, height_mm) VALUES
(17, 'Air', 155),
(18, 'AIO', NULL);

INSERT INTO cooler_sockets (product_id, socket) VALUES
(17, 'AM5'), (17, 'AM4'), (17, 'LGA1700'),
(18, 'AM5'), (18, 'AM4'), (18, 'LGA1700');