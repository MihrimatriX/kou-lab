-- Docker'daki MySQL, Windows'tan gelen baglantiyi localhost olarak gormez; bu yuzden 'kou' hesabi '%' icin de acilir.
-- Port yalnizca 127.0.0.1'e baglidir (docker-compose.yml), agdan erisilemez.
CREATE USER IF NOT EXISTS 'kou'@'%' IDENTIFIED BY 'kou_lab';
GRANT SELECT, INSERT, UPDATE, DELETE ON yaz_lab.* TO 'kou'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON kitap.* TO 'kou'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON `Fish`.* TO 'kou'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON pekflix.* TO 'kou'@'%';
