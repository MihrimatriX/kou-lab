
package prolab3;
import java.io.File;
import java.sql.*;
import javax.swing.JOptionPane;

public class Baglanti {

    private static Connection acikBaglanti;

    /**
     * Açık bağlantı varsa onu, yoksa yenisini döndürür.
     * Bağlanılamazsa kullanıcıya mesaj gösterip SQLException fırlatır.
     */
    public static Connection bagla() throws SQLException {
        if (acikBaglanti != null && !acikBaglanti.isClosed()) {
            return acikBaglanti;
        }
        // Veritabanı dosyasını proje kök dizinindeki data klasöründe arıyoruz
        String dbName = "netflix_db.accdb";
        File dbFile = new File("data/" + dbName);
        
        // Veritabanı yoksa (veya dosya boşsa) UCanAccess geçerli bir Access dosyası oluşturur
        boolean yeni = !dbFile.exists() || dbFile.length() == 0;
        if (yeni) {
            dbFile.getParentFile().mkdirs();
            dbFile.delete();
        }
        
        // Veritabanı yolunu ayarla
        String dbUrl = "jdbc:ucanaccess://" + dbFile.getAbsolutePath() + (yeni ? ";newDatabaseVersion=V2010" : "");

        try {
            acikBaglanti = DriverManager.getConnection(dbUrl); 
            System.out.println("Veritabanı bağlantısı başarılı!");
        }
        catch(SQLException ex){
            System.out.println("Veritabanı bağlantı hatası: " + ex.getMessage());
            JOptionPane.showMessageDialog(null, "Veritabanı açılamadı: " + dbFile.getPath()
                    + "\nDosya başka bir programda açık olabilir veya klasöre yazma izni yoktur.",
                    "Veritabanı hatası", JOptionPane.ERROR_MESSAGE);
            throw ex;
        }
        return acikBaglanti;
    }
    
}
