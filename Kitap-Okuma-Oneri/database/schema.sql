-- Kitap Okuma Öneri Sistemi Veritabanı Şeması
-- MySQL 5.7+ için uyumludur

SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS kitap CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE kitap;

-- Kullanıcılar Tablosu
CREATE TABLE IF NOT EXISTS bx_users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL, -- PBKDF2 özeti (PasswordHash.java)
    location VARCHAR(255),
    age VARCHAR(10),
    book_number INT DEFAULT 0,
    INDEX idx_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Kitaplar Tablosu
CREATE TABLE IF NOT EXISTS bx_books (
    isbn VARCHAR(20) PRIMARY KEY,
    book_title VARCHAR(500),
    book_author VARCHAR(255),
    year_of_publication VARCHAR(10),
    publisher VARCHAR(255),
    image_url_s VARCHAR(500),
    image_url_m VARCHAR(500),
    image_url_l VARCHAR(500),
    INDEX idx_title (book_title(100)),
    INDEX idx_author (book_author)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Kitap Değerlendirmeleri Tablosu
CREATE TABLE IF NOT EXISTS bx_book_ratings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    isbn VARCHAR(20) NOT NULL,
    book_rating INT NOT NULL CHECK (book_rating >= 1 AND book_rating <= 10),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_user_book (user_id, isbn),
    FOREIGN KEY (user_id) REFERENCES bx_users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (isbn) REFERENCES bx_books(isbn) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_isbn (isbn),
    INDEX idx_rating (book_rating)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Örnek Admin Kullanıcısı (user_id = 1), şifre: admin123
INSERT INTO bx_users (user_id, username, password, location, age, book_number) 
VALUES (1, 'admin', 'pbkdf2$600000$RDcCP19uXW6jLyYAdgGlrg==$s4N8gXlvcghObEhFl9eb1G/uUeDSHtJQHBgePcMEct0=', 'İstanbul', '25', 0)
ON DUPLICATE KEY UPDATE username=username;

-- Uygulama hesabı; şifreyi değiştirirseniz db.properties dosyasını da güncelleyin.
CREATE USER IF NOT EXISTS 'kou'@'localhost' IDENTIFIED BY 'kou_lab';
CREATE USER IF NOT EXISTS 'kou'@'127.0.0.1' IDENTIFIED BY 'kou_lab';
GRANT SELECT, INSERT, UPDATE, DELETE ON kitap.* TO 'kou'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON kitap.* TO 'kou'@'127.0.0.1';

