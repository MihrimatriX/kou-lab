-- PekFlix veritabanı (MySQL 5.7+ / 8+). Yönetici hesabıyla bir kez çalıştırın:
--   mysql -u root -p < database/schema.sql

SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS pekflix CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE pekflix;

CREATE TABLE IF NOT EXISTS kullanici (
    kullaniciId    INT AUTO_INCREMENT PRIMARY KEY,
    kullaniciAdi   VARCHAR(100) NOT NULL,
    kullaniciPosta VARCHAR(191) NOT NULL UNIQUE,
    kullaniciSifre VARCHAR(255) NOT NULL,   -- PBKDF2 özeti (PasswordHash.java)
    dogumTarih     VARCHAR(10)              -- gg-aa-yyyy
);

-- Uygulama sütunları sırayla okur (2..7); sırayı değiştirmeyin
CREATE TABLE IF NOT EXISTS program (
    programId    INT AUTO_INCREMENT PRIMARY KEY,
    programAdi   VARCHAR(255) NOT NULL,
    programTipi  VARCHAR(50)  NOT NULL,     -- Film / Dizi
    programTuru  VARCHAR(100) NOT NULL,
    uzunluk      INT NOT NULL,              -- dakika
    bolumSayisi  INT NOT NULL,
    puan         INT NOT NULL
);

CREATE TABLE IF NOT EXISTS kullaniciprogram (
    kullaniciProgramId INT AUTO_INCREMENT PRIMARY KEY,
    kullaniciId        INT NOT NULL,
    programId          INT NOT NULL,
    izlenmeSure        INT NOT NULL DEFAULT 0,
    UNIQUE KEY uq_kullanici_program (kullaniciId, programId),
    FOREIGN KEY (kullaniciId) REFERENCES kullanici(kullaniciId) ON DELETE CASCADE,
    FOREIGN KEY (programId) REFERENCES program(programId) ON DELETE CASCADE
);

-- Örnek kullanıcı: demo@pekflix.local / demo123
INSERT IGNORE INTO kullanici (kullaniciId, kullaniciAdi, kullaniciPosta, kullaniciSifre, dogumTarih) VALUES
(1, 'Demo', 'demo@pekflix.local', 'pbkdf2$600000$SWiqytwDSmodMZvj3r+zog==$4SXAYjUpLg0DeRt7qyrUIAYvT7bcFRg8hAgFeZK+aZY=', '01-01-2000');

INSERT IGNORE INTO program (programId, programAdi, programTipi, programTuru, uzunluk, bolumSayisi, puan) VALUES
(1, 'Örnek Film 1', 'Film', 'Aksiyon', 120, 1, 8),
(2, 'Örnek Film 2', 'Film', 'Komedi', 95, 1, 7),
(3, 'Örnek Film 3', 'Film', 'Bilim Kurgu', 140, 1, 9),
(4, 'Örnek Dizi 1', 'Dizi', 'Drama', 45, 24, 8),
(5, 'Örnek Dizi 2', 'Dizi', 'Gerilim', 50, 10, 9),
(6, 'Örnek Belgesel', 'Dizi', 'Belgesel', 60, 6, 8);

-- "İZLE" butonu, giriş yapan kullanıcının seçili programdaki izlenme süresini günceller; kayıt yoksa ekler
INSERT IGNORE INTO kullaniciprogram (kullaniciProgramId, kullaniciId, programId, izlenmeSure) VALUES (1, 1, 1, 0);

-- Uygulama hesabı; şifreyi değiştirirseniz db.properties dosyasını da güncelleyin.
CREATE USER IF NOT EXISTS 'kou'@'localhost' IDENTIFIED BY 'kou_lab';
CREATE USER IF NOT EXISTS 'kou'@'127.0.0.1' IDENTIFIED BY 'kou_lab';
GRANT SELECT, INSERT, UPDATE, DELETE ON pekflix.* TO 'kou'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON pekflix.* TO 'kou'@'127.0.0.1';
