-- Örnek Veri Ekleme Scripti
-- Bu script bazı örnek kitaplar ve kullanıcılar ekler

USE kitap;

-- Örnek Kitaplar
INSERT INTO bx_books (isbn, book_title, book_author, year_of_publication, publisher, image_url_s, image_url_m, image_url_l) VALUES
('9780142437230', 'Savaş ve Barış', 'Lev Tolstoy', '1869', 'Penguin Classics', '', '', 'https://images-na.ssl-images-amazon.com/images/I/41F3VZGV7XL.jpg'),
('9780061120084', '1984', 'George Orwell', '1949', 'HarperCollins', '', '', 'https://images-na.ssl-images-amazon.com/images/I/51yH7XG0IaL.jpg'),
('9780486264645', 'Suç ve Ceza', 'Fyodor Dostoyevski', '1866', 'Dover Publications', '', '', 'https://images-na.ssl-images-amazon.com/images/I/51QK5YVZZ7L.jpg'),
('9780140447936', 'Bülbülü Öldürmek', 'Harper Lee', '1960', 'Penguin Books', '', '', 'https://images-na.ssl-images-amazon.com/images/I/41j-s9fHJcL.jpg'),
('9780553213697', 'Sefiller', 'Victor Hugo', '1862', 'Bantam Classics', '', '', 'https://images-na.ssl-images-amazon.com/images/I/51QK5YVZZ7L.jpg')
ON DUPLICATE KEY UPDATE book_title=book_title;

-- Örnek Kullanıcılar
INSERT INTO bx_users (username, password, location, age, book_number) VALUES
('testuser1', 'test123', 'Ankara', '30', 5),
('testuser2', 'test123', 'İzmir', '25', 8),
('testuser3', 'test123', 'Bursa', '35', 12)
ON DUPLICATE KEY UPDATE username=username;

-- Örnek Değerlendirmeler (user_id = 2 için)
-- Önce kullanıcı ID'sini alalım
SET @user1_id = (SELECT user_id FROM bx_users WHERE username = 'testuser1' LIMIT 1);
SET @user2_id = (SELECT user_id FROM bx_users WHERE username = 'testuser2' LIMIT 1);

-- testuser1 değerlendirmeleri
INSERT INTO bx_book_ratings (user_id, isbn, book_rating) 
SELECT @user1_id, isbn, FLOOR(RAND() * 10) + 1 FROM bx_books LIMIT 5
ON DUPLICATE KEY UPDATE book_rating=book_rating;

-- testuser2 değerlendirmeleri
INSERT INTO bx_book_ratings (user_id, isbn, book_rating) 
SELECT @user2_id, isbn, FLOOR(RAND() * 10) + 1 FROM bx_books LIMIT 8
ON DUPLICATE KEY UPDATE book_rating=book_rating;

-- book_number güncellemesi
UPDATE bx_users SET book_number = (SELECT COUNT(*) FROM bx_book_ratings WHERE user_id = bx_users.user_id);

