package prolab3;

import java.sql.*;

/**
 * Veritabanı tablolarını oluşturan sınıf
 */
public class DatabaseInitializer {
    
    public static void initializeDatabase() {
        try {
            Connection con = Baglanti.bagla();
            Statement stmt = con.createStatement();
            boolean programTablosuYeni = false;
            
            // Kullanıcı tablosu
            try {
                stmt.execute("CREATE TABLE kullanici (" +
                    "id AUTOINCREMENT PRIMARY KEY, " +
                    "isim VARCHAR(255), " +
                    "email VARCHAR(255), " +
                    "parola VARCHAR(255), " +
                    "dogumTarihi VARCHAR(50)" +
                    ")");
                System.out.println("kullanici tablosu oluşturuldu.");
            } catch (SQLException e) {
                if (e.getMessage().contains("already exists")) {
                    System.out.println("kullanici tablosu zaten mevcut.");
                } else {
                    System.out.println("kullanici tablosu oluşturulurken hata: " + e.getMessage());
                }
            }
            
            // Tür tablosu
            try {
                stmt.execute("CREATE TABLE tur (" +
                    "id AUTOINCREMENT PRIMARY KEY, " +
                    "adi VARCHAR(255)" +
                    ")");
                System.out.println("tur tablosu oluşturuldu.");
                
                // Varsayılan türleri ekle
                String[] turler = {"Aksiyon", "Bilim Kurgu", "Anime", "Belgesel", "Bilim ve Doğa", 
                                  "Çocuk ve Aile", "Drama", "Fantastik Yapımlar", "Macera", "Korku", 
                                  "Komedi", "Gerilim", "Romantik", "Reality Program"};
                PreparedStatement ps = con.prepareStatement("INSERT INTO tur (adi) VALUES (?)");
                for (String tur : turler) {
                    ps.setString(1, tur);
                    try {
                        ps.executeUpdate();
                    } catch (SQLException ex) {
                        // Zaten varsa ekleme
                    }
                }
                ps.close();
            } catch (SQLException e) {
                if (e.getMessage().contains("already exists")) {
                    System.out.println("tur tablosu zaten mevcut.");
                } else {
                    System.out.println("tur tablosu oluşturulurken hata: " + e.getMessage());
                }
            }
            
            // Program tablosu
            try {
                stmt.execute("CREATE TABLE program (" +
                    "id AUTOINCREMENT PRIMARY KEY, " +
                    "adi VARCHAR(255), " +
                    "tipi VARCHAR(50), " +
                    "uzunluk FLOAT, " +
                    "bolum INT" +
                    ")");
                programTablosuYeni = true;
                System.out.println("program tablosu oluşturuldu.");
            } catch (SQLException e) {
                if (e.getMessage().contains("already exists")) {
                    System.out.println("program tablosu zaten mevcut.");
                } else {
                    System.out.println("program tablosu oluşturulurken hata: " + e.getMessage());
                }
            }
            
            // Program-Tür ilişki tablosu
            try {
                stmt.execute("CREATE TABLE programtur (" +
                    "programID INT, " +
                    "turID INT, " +
                    "PRIMARY KEY (programID, turID)" +
                    ")");
                System.out.println("programtur tablosu oluşturuldu.");
            } catch (SQLException e) {
                if (e.getMessage().contains("already exists")) {
                    System.out.println("programtur tablosu zaten mevcut.");
                } else {
                    System.out.println("programtur tablosu oluşturulurken hata: " + e.getMessage());
                }
            }
            
            // Kullanıcı-Program ilişki tablosu
            try {
                stmt.execute("CREATE TABLE kullaniciprogram (" +
                    "kullaniciID INT, " +
                    "programID INT, " +
                    "tarih VARCHAR(50), " +
                    "sure FLOAT, " +
                    "bolum INT, " +
                    "puan INT, " +
                    "PRIMARY KEY (kullaniciID, programID)" +
                    ")");
                System.out.println("kullaniciprogram tablosu oluşturuldu.");
            } catch (SQLException e) {
                if (e.getMessage().contains("already exists")) {
                    System.out.println("kullaniciprogram tablosu zaten mevcut.");
                } else {
                    System.out.println("kullaniciprogram tablosu oluşturulurken hata: " + e.getMessage());
                }
            }
            
            // Örnek programlar yalnızca ilk açılışta eklenir, yoksa her açılışta çoğalır
            if (programTablosuYeni) {
                insertSamplePrograms(con);
            }
            
            stmt.close();
            System.out.println("Veritabanı başlatma tamamlandı!");
            
        } catch (SQLException e) {
            System.out.println("Veritabanı başlatma hatası: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    private static void insertSamplePrograms(Connection con) {
        try {
            // Örnek programlar ekle
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO program (adi, tipi, uzunluk, bolum) VALUES (?, ?, ?, ?)");
            
            // Filmler
            ps.setString(1, "Inception");
            ps.setString(2, "film");
            ps.setFloat(3, 148.0f);
            ps.setInt(4, 0);
            try { ps.executeUpdate(); } catch (SQLException e) {}
            
            ps.setString(1, "The Matrix");
            ps.setString(2, "film");
            ps.setFloat(3, 136.0f);
            ps.setInt(4, 0);
            try { ps.executeUpdate(); } catch (SQLException e) {}
            
            ps.setString(1, "Interstellar");
            ps.setString(2, "film");
            ps.setFloat(3, 169.0f);
            ps.setInt(4, 0);
            try { ps.executeUpdate(); } catch (SQLException e) {}
            
            // Diziler
            ps.setString(1, "Breaking Bad");
            ps.setString(2, "dizi");
            ps.setFloat(3, 47.0f);
            ps.setInt(4, 62);
            try { ps.executeUpdate(); } catch (SQLException e) {}
            
            ps.setString(1, "Game of Thrones");
            ps.setString(2, "dizi");
            ps.setFloat(3, 55.0f);
            ps.setInt(4, 73);
            try { ps.executeUpdate(); } catch (SQLException e) {}
            
            ps.setString(1, "Stranger Things");
            ps.setString(2, "dizi");
            ps.setFloat(3, 50.0f);
            ps.setInt(4, 34);
            try { ps.executeUpdate(); } catch (SQLException e) {}
            
            ps.close();
            
            // Program-Tür ilişkilerini ekle
            PreparedStatement ps2 = con.prepareStatement(
                "INSERT INTO programtur (programID, turID) VALUES (?, ?)");
            
            // Inception -> Bilim Kurgu, Aksiyon, Gerilim
            ps2.setInt(1, 1);
            ps2.setInt(2, 2); // Bilim Kurgu
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            ps2.setInt(1, 1);
            ps2.setInt(2, 1); // Aksiyon
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            ps2.setInt(1, 1);
            ps2.setInt(2, 12); // Gerilim
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            
            // The Matrix -> Bilim Kurgu, Aksiyon
            ps2.setInt(1, 2);
            ps2.setInt(2, 2); // Bilim Kurgu
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            ps2.setInt(1, 2);
            ps2.setInt(2, 1); // Aksiyon
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            
            // Interstellar -> Bilim Kurgu, Drama
            ps2.setInt(1, 3);
            ps2.setInt(2, 2); // Bilim Kurgu
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            ps2.setInt(1, 3);
            ps2.setInt(2, 7); // Drama
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            
            // Breaking Bad -> Drama, Gerilim
            ps2.setInt(1, 4);
            ps2.setInt(2, 7); // Drama
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            ps2.setInt(1, 4);
            ps2.setInt(2, 12); // Gerilim
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            
            // Game of Thrones -> Drama, Fantastik, Macera
            ps2.setInt(1, 5);
            ps2.setInt(2, 7); // Drama
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            ps2.setInt(1, 5);
            ps2.setInt(2, 8); // Fantastik
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            ps2.setInt(1, 5);
            ps2.setInt(2, 9); // Macera
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            
            // Stranger Things -> Bilim Kurgu, Gerilim, Drama
            ps2.setInt(1, 6);
            ps2.setInt(2, 2); // Bilim Kurgu
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            ps2.setInt(1, 6);
            ps2.setInt(2, 12); // Gerilim
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            ps2.setInt(1, 6);
            ps2.setInt(2, 7); // Drama
            try { ps2.executeUpdate(); } catch (SQLException e) {}
            
            ps2.close();
            
        } catch (SQLException e) {
            System.out.println("Örnek programlar eklenirken hata: " + e.getMessage());
        }
    }
}

