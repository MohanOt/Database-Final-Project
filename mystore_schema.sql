-- Question 1: Create a complete DBMS using MySQL--

-- ecommerce_schema.sql
-- Creates database, tables, constraints, and sample data for testing.

-- 1) Create database
CREATE DATABASE IF NOT EXISTS `mystore_db`
CHARACTER SET = utf8mb4
USE `mystore_db`;

-- 2) Helpers: drop existing tables (safe when re-running)(If at all you are beginnign afresh)
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS addresses;
DROP TABLE IF EXISTS wishlists;
DROP TABLE IF EXISTS wishlist_items;
DROP TABLE IF EXISTS product_images;
DROP TABLE IF EXISTS product_categories;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;
DROP TABLE IF EXISTS reviews;
SET FOREIGN_KEY_CHECKS = 1;

-- 3) Roles (user roles)
CREATE TABLE roles (
  role_id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_name VARCHAR(30) NOT NULL UNIQUE,
  description VARCHAR(255),
  PRIMARY KEY (role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4) Users
CREATE TABLE users (
  user_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_id TINYINT UNSIGNED NOT NULL DEFAULT 1,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL, -- store hashed passwords
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100),
  phone VARCHAR(30),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5) Categories
CREATE TABLE categories (
  category_id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  parent_id SMALLINT UNSIGNED DEFAULT NULL,
  name VARCHAR(100) NOT NULL,
  slug VARCHAR(120) NOT NULL UNIQUE,
  description TEXT,
  PRIMARY KEY (category_id),
  CONSTRAINT fk_cat_parent FOREIGN KEY (parent_id) REFERENCES categories(category_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6) Suppliers
CREATE TABLE suppliers (
  supplier_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(200) NOT NULL,
  contact_name VARCHAR(150),
  contact_phone VARCHAR(30),
  contact_email VARCHAR(255),
  address TEXT,
  PRIMARY KEY (supplier_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7) Products
CREATE TABLE products (
  product_id CHAR(8) NOT NULL, -- short SKU-like id (you can also use INT AUTO_INCREMENT)
  supplier_id INT UNSIGNED,
  name VARCHAR(255) NOT NULL,
  sku VARCHAR(64) NOT NULL UNIQUE,
  description TEXT,
  price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
  weight DECIMAL(8,3) DEFAULT NULL,
  active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (product_id),
  INDEX idx_products_name (name),
  CONSTRAINT fk_products_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8) Product ⇄ Category (many-to-many)
CREATE TABLE product_categories (
  product_id CHAR(8) NOT NULL,
  category_id SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (product_id, category_id),
  CONSTRAINT fk_pc_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pc_category FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 9) Product Images (one-to-many)
CREATE TABLE product_images (
  image_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  product_id CHAR(8) NOT NULL,
  file_path VARCHAR(400) NOT NULL, -- path/URL to image
  alt_text VARCHAR(255),
  is_primary TINYINT(1) DEFAULT 0,
  sort_order SMALLINT UNSIGNED DEFAULT 0,
  PRIMARY KEY (image_id),
  INDEX idx_product_images_product (product_id),
  CONSTRAINT fk_pi_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 10) Inventory (tracks stock per product)
CREATE TABLE inventory (
  product_id CHAR(8) NOT NULL,
  quantity INT NOT NULL DEFAULT 0,
  restock_threshold INT NOT NULL DEFAULT 5,
  last_restock DATETIME,
  PRIMARY KEY (product_id),
  CONSTRAINT fk_inv_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 11) Addresses (one user can have many addresses)
CREATE TABLE addresses (
  address_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id INT UNSIGNED NOT NULL,
  label VARCHAR(60) DEFAULT 'Home', -- e.g., Home, Work
  line1 VARCHAR(255) NOT NULL,
  line2 VARCHAR(255),
  city VARCHAR(120) NOT NULL,
  state VARCHAR(120),
  postal_code VARCHAR(30),
  country VARCHAR(100) NOT NULL DEFAULT 'Country',
  is_default TINYINT(1) DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (address_id),
  CONSTRAINT fk_addr_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 12) Orders
CREATE TABLE `orders` (
  order_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id INT UNSIGNED NOT NULL,
  address_id INT UNSIGNED, -- shipping address
  order_number VARCHAR(40) NOT NULL UNIQUE,
  status VARCHAR(30) NOT NULL DEFAULT 'pending', -- e.g., pending, paid, shipped, delivered, cancelled
  total_amount DECIMAL(12,2) NOT NULL CHECK (total_amount >= 0),
  shipping_cost DECIMAL(8,2) NOT NULL DEFAULT 0,
  placed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (order_id),
  INDEX idx_orders_user (user_id),
  CONSTRAINT fk_order_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_order_address FOREIGN KEY (address_id) REFERENCES addresses(address_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 13) Order Items (many items per order)
CREATE TABLE order_items (
  order_id BIGINT UNSIGNED NOT NULL,
  product_id CHAR(8) NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
  quantity INT UNSIGNED NOT NULL DEFAULT 1,
  line_total DECIMAL(12,2) GENERATED ALWAYS AS (unit_price * quantity) VIRTUAL,
  PRIMARY KEY (order_id, product_id),
  CONSTRAINT fk_oi_order FOREIGN KEY (order_id) REFERENCES `orders`(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_oi_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 14) Payments (one-to-one-ish with orders; multiple payments allowed for retries/refunds)
CREATE TABLE payments (
  payment_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  provider VARCHAR(60) NOT NULL, -- e.g., stripe, paypal
  provider_txn_id VARCHAR(120),
  amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
  currency VARCHAR(10) NOT NULL DEFAULT 'USD',
  status VARCHAR(30) NOT NULL DEFAULT 'initiated', -- initiated, succeeded, failed, refunded
  processed_at DATETIME,
  PRIMARY KEY (payment_id),
  INDEX idx_payments_order (order_id),
  CONSTRAINT fk_pay_order FOREIGN KEY (order_id) REFERENCES `orders`(order_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 15) Reviews (users review products)
CREATE TABLE reviews (
  review_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  product_id CHAR(8) NOT NULL,
  user_id INT UNSIGNED NOT NULL,
  rating TINYINT UNSIGNED NOT NULL CHECK (rating BETWEEN 1 AND 5),
  title VARCHAR(200),
  body TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (review_id),
  INDEX idx_reviews_product (product_id),
  CONSTRAINT fk_rev_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_rev_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 16) Wishlists (user -> wishlist items)
CREATE TABLE wishlists (
  wishlist_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id INT UNSIGNED NOT NULL,
  name VARCHAR(120) DEFAULT 'My Wishlist',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (wishlist_id),
  CONSTRAINT fk_wl_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE wishlist_items (
  wishlist_id INT UNSIGNED NOT NULL,
  product_id CHAR(8) NOT NULL,
  added_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (wishlist_id, product_id),
  CONSTRAINT fk_wli_wishlist FOREIGN KEY (wishlist_id) REFERENCES wishlists(wishlist_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_wli_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- Indexes to speed up product searches
CREATE INDEX idx_products_price ON products(price);
CREATE INDEX idx_products_sku ON products(sku);

--  Seed data (minimal) — optional, helps testing
INSERT INTO roles (role_name, description) VALUES
('customer', 'End user who buys products'),
('admin', 'Administrator with elevated privileges');

INSERT INTO users (role_id, email, password_hash, first_name, last_name, phone)
VALUES
(1, 'alice@example.com', 'HASHED_PASSWORD', 'Alice', 'Smith', '+123456789'),
(1, 'bob@example.com', 'HASHED_PASSWORD', 'Bob', 'Jones', '+1987654321'),
(2, 'admin@example.com', 'HASHED_PASSWORD', 'Site', 'Admin', '+1000000000');

INSERT INTO suppliers (name, contact_name, contact_phone, contact_email, address)
VALUES ('Acme Electronics', 'Jane Supplier', '+11111111', 'jane@acme.example', '123 Supplier Lane');

-- Add categories
INSERT INTO categories (name, slug, description) VALUES
('Electronics', 'electronics', 'Electronic devices and accessories'),
('Fashion', 'fashion', 'Clothes and accessories'),
('Home', 'home', 'Home and kitchen');

-- Add products (use fixed product_id values)
INSERT INTO products (product_id, supplier_id, name, sku, description, price, weight)
VALUES
('P0000001', 1, 'Ultra Laptop Pro', 'ULTRA-LAP-001', 'Powerful laptop with 16GB RAM', 1299.00, 1.8),
('P0000002', 1, 'Noise Cancelling Headphones', 'NC-HEAD-002', 'Comfortable headphones', 199.99, 0.4),
('P0000003', 1, 'Wireless Mouse', 'MOUSE-WL-003', 'Ergonomic wireless mouse', 25.00, 0.1);

-- Link products to categories
INSERT INTO product_categories (product_id, category_id) VALUES
('P0000001', 1),
('P0000002', 1),
('P0000003', 1);

-- Inventory
INSERT INTO inventory (product_id, quantity, restock_threshold, last_restock) VALUES
('P0000001', 10, 3, NOW()),
('P0000002', 25, 5, NOW()),
('P0000003', 100, 10, NOW());

-- Product images (sample paths)
INSERT INTO product_images (product_id, file_path, alt_text, is_primary, sort_order) VALUES
('P0000001', 'images/product-1.jpg', 'Ultra Laptop Pro', 1, 0),
('P0000002', 'images/product-2.jpg', 'Noise Cancelling Headphones', 1, 0),
('P0000003', 'images/product-3.jpg', 'Wireless Mouse', 1, 0);

-- Create an address for Alice
INSERT INTO addresses (user_id, label, line1, city, state, postal_code, country, is_default)
VALUES (1, 'Home', '12 Oak Street', 'Nairobi', 'Nairobi County', '00100', 'Kenya', 1);

-- Create an order for Alice
INSERT INTO `orders` (user_id, address_id, order_number, status, total_amount, shipping_cost)
VALUES (1, 1, CONCAT('ORD-', DATE_FORMAT(NOW(), '%Y%m%d'), '-0001'), 'pending', 1524.99, 25.00);

-- retrieve the inserted order id then insert items (we use last_insert_id())
SET @last_order_id = LAST_INSERT_ID();

INSERT INTO order_items (order_id, product_id, unit_price, quantity)
VALUES
(@last_order_id, 'P0000001', 1299.00, 1),
(@last_order_id, 'P0000003', 25.00, 1);

-- a payment attempt
INSERT INTO payments (order_id, provider, provider_txn_id, amount, currency, status, processed_at)
VALUES (@last_order_id, 'stripe', 'ch_1Example', 1324.00, 'USD', 'succeeded', NOW());

-- create wishlist for Bob and add item
INSERT INTO wishlists (user_id, name) VALUES (2, 'Bob''s wishlist');
SET @wl = LAST_INSERT_ID();
INSERT INTO wishlist_items (wishlist_id, product_id) VALUES (@wl, 'P0000002');

-- sample review
INSERT INTO reviews (product_id, user_id, rating, title, body)
VALUES ('P0000003', 1, 5, 'Great mouse', 'Comfortable and great battery life.');

-- Final notes: Ensure foreign key checks are on
SET FOREIGN_KEY_CHECKS = 1;


