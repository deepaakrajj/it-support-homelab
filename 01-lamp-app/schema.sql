-- Run with: sudo mysql < schema.sql   (replace CHANGE_ME first)
CREATE DATABASE IF NOT EXISTS labdb CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'labuser'@'localhost' IDENTIFIED BY 'CHANGE_ME';
GRANT SELECT, INSERT, UPDATE ON labdb.* TO 'labuser'@'localhost';
FLUSH PRIVILEGES;
USE labdb;
CREATE TABLE IF NOT EXISTS equipment (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  category VARCHAR(50) NOT NULL,
  asset_tag VARCHAR(20) NOT NULL UNIQUE,
  status ENUM('available','checked_out') NOT NULL DEFAULT 'available',
  checked_out_by VARCHAR(100) NULL,
  checked_out_at DATETIME NULL
);
INSERT IGNORE INTO equipment (name, category, asset_tag) VALUES
('Dell Latitude 5450','Laptop','ASU-LT-001'),
('MacBook Pro 14','Laptop','ASU-LT-002'),
('Epson PowerLite Projector','Projector','ASU-PJ-001'),
('Logitech C920 Webcam','Peripheral','ASU-PR-001'),
('TI-84 Plus CE Calculator','Calculator','ASU-CA-001'),
('Raspberry Pi 5 Kit','Dev Board','ASU-DB-001');
