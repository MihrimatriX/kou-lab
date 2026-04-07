-- OCR Fis Okuma Veritabanı Şeması
-- MySQL veritabanı oluşturma scripti

-- Veritabanını oluştur (eğer yoksa)
CREATE DATABASE IF NOT EXISTS `Fish` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE `Fish`;

-- Admin tablosu (kullanıcı girişi için)
CREATE TABLE IF NOT EXISTS `admin` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `KullaniciAdi` varchar(100) NOT NULL,
  `Sifre` varchar(100) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fış verileri tablosu
CREATE TABLE IF NOT EXISTS `fistabani` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `companyname` varchar(255) DEFAULT NULL,
  `tarih` varchar(100) DEFAULT NULL,
  `fisno` int(11) DEFAULT NULL,
  `urunkdvfiyat` text DEFAULT NULL,
  `toplam` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Varsayılan admin kullanıcısı ekle
-- Kullanıcı adı: admin, Şifre: admin123
INSERT INTO `admin` (`KullaniciAdi`, `Sifre`) VALUES 
('admin', 'admin123')
ON DUPLICATE KEY UPDATE `KullaniciAdi`=`KullaniciAdi`;

-- Örnek veri (opsiyonel)
-- INSERT INTO `fistabani` (`companyname`, `tarih`, `fisno`, `urunkdvfiyat`, `toplam`) VALUES
-- ('Örnek Şirket A.S.', '01.01.2024', 12345, '100.00', '118.00');

