-- E-Library veritabanı (MySQL 8+ / MariaDB). Yönetici hesabıyla bir kez çalıştırın:
--   mysql -u root -p < schema.sql

CREATE DATABASE IF NOT EXISTS yaz_lab CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS yaz_lab.kullanicilar (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    isim     VARCHAR(25)  NOT NULL UNIQUE,
    sifre    VARCHAR(255) NOT NULL,          -- PBKDF2 özeti (Sifreleme.cs)
    location VARCHAR(50)
);

-- Uygulama hesabı; şifreyi değiştirirseniz appsettings.json'u da güncelleyin.
CREATE USER IF NOT EXISTS 'kou'@'localhost' IDENTIFIED BY 'kou_lab';
CREATE USER IF NOT EXISTS 'kou'@'127.0.0.1' IDENTIFIED BY 'kou_lab';
GRANT SELECT, INSERT, UPDATE, DELETE ON yaz_lab.* TO 'kou'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON yaz_lab.* TO 'kou'@'127.0.0.1';
