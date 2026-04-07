
package prolab3;
import java.io.File;
import java.sql.*;

public class Baglanti {

    public static Connection bagla(){
        // Veritabanı dosyasını proje kök dizinindeki data klasöründe arıyoruz
        String dbName = "netflix_db.accdb";
        File dbFile = new File("data/" + dbName);
        
        // Veritabanı yoksa oluştur
        if (!dbFile.exists()) {
            try {
                dbFile.getParentFile().mkdirs();
                dbFile.createNewFile();
            } catch (Exception e) {
                System.out.println("Veritabanı dosyası oluşturulamadı: " + e.getMessage());
            }
        }
        
        // Veritabanı yolunu ayarla
        String dbUrl = "jdbc:ucanaccess://" + dbFile.getAbsolutePath();
        
        Connection con = null;

        try {
            Class.forName("net.ucanaccess.jdbc.UcanaccessDriver");
            con = DriverManager.getConnection(dbUrl); 
            System.out.println("Veritabanı bağlantısı başarılı!");
        }
        catch(Exception ex){
            System.out.println("Veritabanı bağlantı hatası: " + ex.getMessage());
            ex.printStackTrace();
        }
        return con;
    }
    
}
