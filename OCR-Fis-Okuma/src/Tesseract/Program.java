package Tesseract;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.logging.Level;
import java.util.logging.Logger;
import javax.swing.JOptionPane;

public class Program 
{
    private Connection con = null;
    private Statement statement = null;
    private PreparedStatement preparedStatement = null;

    public ArrayList<Veri> VeriGetir() {
        ArrayList<Veri> cikti = new ArrayList<Veri>();
        if (!bagliMi()) return null;
        try
        {
            statement = con.createStatement();
            String sorgu = "Select * From fistabani";/* Buraya Sorgu Gelecek */
            ResultSet rs = statement.executeQuery(sorgu);
            
            while(rs.next())
            {
                int fis = rs.getInt("fisno");
                String companyName = rs.getString("companyname");
                String tarih = rs.getString("tarih");
                String toplamfiyat = rs.getString("toplam");
                String urunkdvfiyat = rs.getString("urunkdvfiyat"); 
                cikti.add(new Veri(rs.getInt("id"), fis, companyName, tarih, urunkdvfiyat, toplamfiyat));
            }
            //con.close();
            return cikti;
        }
        catch(SQLException ex)
        {
            Logger.getLogger(Program.class.getName()).log(Level.SEVERE, null, ex);     
            return null;
        }
    }
    
    public ArrayList<Veri> VeriGuncelAra(String Company, String Date) {
        ArrayList<Veri> cikti = new ArrayList<Veri>();
        if (!bagliMi()) return null;
        try
        {
            String sorgu;
            // SQL injection önleme için PreparedStatement kullan
            // Eğer her iki parametre de boşsa, tüm kayıtları getir
            if ((Company == null || Company.trim().isEmpty()) && 
                (Date == null || Date.trim().isEmpty())) {
                sorgu = "select * from fistabani";
                preparedStatement = con.prepareStatement(sorgu);
            } else {
                // Dinamik WHERE koşulları oluştur
                StringBuilder whereClause = new StringBuilder("select * from fistabani where 1=1");
                if (Company != null && !Company.trim().isEmpty()) {
                    // adın bir parçası yeter; büyük/küçük harf ayrımını tablonun _ci karşılaştırması kaldırır
                    whereClause.append(" and companyname like ? escape '!'");
                }
                if (Date != null && !Date.trim().isEmpty()) {
                    whereClause.append(" and tarih = ?");
                }
                
                sorgu = whereClause.toString();
                preparedStatement = con.prepareStatement(sorgu);
                
                int paramIndex = 1;
                if (Company != null && !Company.trim().isEmpty()) {
                    preparedStatement.setString(paramIndex++, "%" + likeKacis(Company.trim()) + "%");
                }
                if (Date != null && !Date.trim().isEmpty()) {
                    preparedStatement.setString(paramIndex++, Date.trim());
                }
            }
            
            ResultSet rs = preparedStatement.executeQuery();
            
            while(rs.next())
            {
                int fis = rs.getInt("fisno");
                String companyName = rs.getString("companyname");
                String tarih = rs.getString("tarih");
                String toplamfiyat = rs.getString("toplam");
                String UrunKDVFiyat = rs.getString("urunkdvfiyat"); 
                cikti.add(new Veri(rs.getInt("id"), fis, companyName, tarih, UrunKDVFiyat, toplamfiyat));
            }
            return cikti;
        }
        catch(SQLException ex)
        {
            Logger.getLogger(Program.class.getName()).log(Level.SEVERE, null, ex);     
            return null;
        }
    }
    
    // % ve _ aranan metinde geçerse joker sayılmasın
    private static String likeKacis(String metin) {
        return metin.replace("!", "!!").replace("%", "!%").replace("_", "!_");
    }
    
    public void veriSil(int id) {
        String sorgu = "Delete from fistabani where id = ?"; //Silme Sorgusu
        if (!bagliMi()) return;
 
        try
        {
            preparedStatement = con.prepareStatement(sorgu);
            preparedStatement.setInt(1, id);    
            preparedStatement.executeUpdate();
        }
        catch(SQLException ex)
        {
            Logger.getLogger(Program.class.getName()).log(Level.SEVERE, null, ex);
        }                
    }
    
    public boolean VeriEkle(String compname, String tarih, int fis, String urunkdvfiyat, String top) {
        // SQL injection önleme için PreparedStatement parametreleri kullan
        String sorgu = "INSERT INTO `fistabani` (`companyname`, `tarih`, `fisno`, `urunkdvfiyat`, `toplam`) VALUES (?, ?, ?, ?, ?)";    
        if (!bagliMi()) return false;
        try{
            preparedStatement = con.prepareStatement(sorgu);
            preparedStatement.setString(1, compname);
            preparedStatement.setString(2, tarih);
            preparedStatement.setInt(3, fis);
            preparedStatement.setString(4, urunkdvfiyat);
            preparedStatement.setString(5, top);
            preparedStatement.executeUpdate();
            return true;
        }
        catch(SQLException ex)
        {
            Logger.getLogger(Program.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }
    
    public boolean girisYap(String kullanici_adi, String parola) {
        String sorgu = "Select id, Sifre From admin where KullaniciAdi = ?";
        if (!bagliMi()) return false;

        try 
        {
            preparedStatement = con.prepareStatement(sorgu);
            preparedStatement.setString(1, kullanici_adi);
            ResultSet rs = preparedStatement.executeQuery();
            if (!rs.next() || !PasswordHash.verify(parola, rs.getString("Sifre"))) {
                return false;
            }
            if (!PasswordHash.isHashed(rs.getString("Sifre"))) {
                // eski düz metin şifreyi özetle değiştir
                int id = rs.getInt("id");
                preparedStatement = con.prepareStatement("Update admin set Sifre = ? where id = ?");
                preparedStatement.setString(1, PasswordHash.hash(parola));
                preparedStatement.setInt(2, id);
                preparedStatement.executeUpdate();
            }
            return true;
        } 
        catch (SQLException ex)
        {
            Logger.getLogger(Program.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        } 
    }
    
    public Program() {
        baglan();
    }

    private void baglan() {
        try 
        {
            con = DriverManager.getConnection(DB.getUrl(), DB.getUser(), DB.getPassword());
            System.out.println("Bağlantı Başarılı. Driver");    
        }
        catch (SQLException ex) 
        {
            con = null;
            System.out.println("Bağlantı Başarısız... " + ex.getMessage());
        }
    }

    /** Bağlantı yoksa yeniden dener; yine kurulamazsa kullanıcıya bildirir. */
    private boolean bagliMi() {
        if (con == null) {
            baglan();
        }
        if (con == null) {
            JOptionPane.showMessageDialog(null, "Veritabanına bağlanılamadı.\n"
                    + "MySQL'in çalıştığını ve db.properties ayarlarını kontrol edin.",
                    "Bağlantı hatası", JOptionPane.ERROR_MESSAGE);
            return false;
        }
        return true;
    }
}
