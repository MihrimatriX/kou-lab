-- Örnek Veri Ekleme Scripti
-- Bu script bazı örnek kitaplar ve kullanıcılar ekler

SET NAMES utf8mb4;
USE kitap;

-- Örnek Kitaplar
INSERT INTO bx_books (isbn, book_title, book_author, year_of_publication, publisher, image_url_s, image_url_m, image_url_l) VALUES
('9780142437230', 'Savaş ve Barış', 'Lev Tolstoy', '1869', 'Penguin Classics', '', '', 'https://images-na.ssl-images-amazon.com/images/I/41F3VZGV7XL.jpg'),
('9780061120084', '1984', 'George Orwell', '1949', 'HarperCollins', '', '', 'https://images-na.ssl-images-amazon.com/images/I/51yH7XG0IaL.jpg'),
('9780486264645', 'Suç ve Ceza', 'Fyodor Dostoyevski', '1866', 'Dover Publications', '', '', 'https://images-na.ssl-images-amazon.com/images/I/51QK5YVZZ7L.jpg'),
('9780140447936', 'Bülbülü Öldürmek', 'Harper Lee', '1960', 'Penguin Books', '', '', 'https://images-na.ssl-images-amazon.com/images/I/41j-s9fHJcL.jpg'),
('9780553213697', 'Sefiller', 'Victor Hugo', '1862', 'Bantam Classics', '', '', 'https://images-na.ssl-images-amazon.com/images/I/51QK5YVZZ7L.jpg'),
-- Öneri için en az 10 kitap oylanmalı; aşağıdakiler yalnızca listeyi tamamlar
('ORNEK-06', 'Örnek Kitap 6', 'Örnek Yazar', '2000', 'Örnek Yayınevi', '', '', ''),
('ORNEK-07', 'Örnek Kitap 7', 'Örnek Yazar', '2000', 'Örnek Yayınevi', '', '', ''),
('ORNEK-08', 'Örnek Kitap 8', 'Örnek Yazar', '2000', 'Örnek Yayınevi', '', '', ''),
('ORNEK-09', 'Örnek Kitap 9', 'Örnek Yazar', '2000', 'Örnek Yayınevi', '', '', ''),
('ORNEK-10', 'Örnek Kitap 10', 'Örnek Yazar', '2000', 'Örnek Yayınevi', '', '', ''),
('ORNEK-11', 'Örnek Kitap 11', 'Örnek Yazar', '2000', 'Örnek Yayınevi', '', '', ''),
('ORNEK-12', 'Örnek Kitap 12', 'Örnek Yazar', '2000', 'Örnek Yayınevi', '', '', ''),
('ORNEK-13', 'Örnek Kitap 13', 'Örnek Yazar', '2000', 'Örnek Yayınevi', '', '', ''),
('ORNEK-14', 'Örnek Kitap 14', 'Örnek Yazar', '2000', 'Örnek Yayınevi', '', '', ''),
('ORNEK-15', 'Örnek Kitap 15', 'Örnek Yazar', '2000', 'Örnek Yayınevi', '', '', '')
ON DUPLICATE KEY UPDATE book_title=book_title;

-- Örnek Kullanıcılar (hepsinin şifresi: test123)
INSERT INTO bx_users (username, password, location, age, book_number) VALUES
('testuser1', 'pbkdf2$600000$ZKHauvDeSYjibK2aQ5qODg==$0Z7fPp0PZ/xVQyHWgwgeP0MMfFRxIRj1HVRXNOHf2Q0=', 'Ankara', '30', 5),
('testuser2', 'pbkdf2$600000$LJSTFMhlcO5CsMfP/vQiXQ==$V2KmnMINBlvWpat2ALicG43ps21aC2XwB5y+SHtzF5E=', 'İzmir', '25', 8),
('testuser3', 'pbkdf2$600000$QveJGJMYTxUUAAxvDKXCOQ==$HZMt3I8BvjeEDgB+66QjTIS43Aevx8viH9pus5M/e0k=', 'Bursa', '35', 12)
ON DUPLICATE KEY UPDATE username=username;

-- Örnek Değerlendirmeler
-- Önce kullanıcı ID'sini alalım
SET @user1_id = (SELECT user_id FROM bx_users WHERE username = 'testuser1' LIMIT 1);
SET @user2_id = (SELECT user_id FROM bx_users WHERE username = 'testuser2' LIMIT 1);
SET @user3_id = (SELECT user_id FROM bx_users WHERE username = 'testuser3' LIMIT 1);

-- testuser1 değerlendirmeleri
INSERT INTO bx_book_ratings (user_id, isbn, book_rating) 
SELECT @user1_id, isbn, FLOOR(RAND() * 10) + 1 FROM bx_books LIMIT 12
ON DUPLICATE KEY UPDATE book_rating=book_rating;

-- testuser2 değerlendirmeleri
INSERT INTO bx_book_ratings (user_id, isbn, book_rating) 
SELECT @user2_id, isbn, FLOOR(RAND() * 10) + 1 FROM bx_books LIMIT 14
ON DUPLICATE KEY UPDATE book_rating=book_rating;

-- testuser3 değerlendirmeleri
INSERT INTO bx_book_ratings (user_id, isbn, book_rating) 
SELECT @user3_id, isbn, FLOOR(RAND() * 10) + 1 FROM bx_books LIMIT 15
ON DUPLICATE KEY UPDATE book_rating=book_rating;

-- book_number güncellemesi
UPDATE bx_users SET book_number = (SELECT COUNT(*) FROM bx_book_ratings WHERE user_id = bx_users.user_id);

