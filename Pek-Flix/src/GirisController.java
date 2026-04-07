import javafx.fxml.FXML;
import javafx.scene.control.Alert;
import javafx.scene.control.TextField;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class GirisController {
    @FXML
    private TextField kullaniciText;
    @FXML
    private TextField sifreText;

    public void girisYap() throws SQLException {
        if (kullaniciText.getText().trim().isEmpty() || sifreText.getText().isEmpty()) {
            Alert uyari = new Alert(Alert.AlertType.WARNING);
            uyari.setTitle(" UYARI ");
            uyari.setHeaderText("Birşeyleri Eksik Doldurdun.");
            uyari.setContentText("Lütfen Tüm Alanları Doldurun.");
            uyari.showAndWait();
            return;
        }

        String kullaniciAd = kullaniciText.getText().trim();
        String sifre = sifreText.getText();

        try {
            Class.forName("com.mysql.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
            return;
        }

        String sql = "SELECT kullaniciPosta, kullaniciSifre FROM kullanici WHERE kullaniciPosta = ? AND kullaniciSifre = ?";
        try (Connection connection = DriverManager.getConnection(
                DbSettings.getUrl(), DbSettings.getUser(), DbSettings.getPassword());
             PreparedStatement pst = connection.prepareStatement(sql)) {
            pst.setString(1, kullaniciAd);
            pst.setString(2, sifre);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    Main.anaPencere.setScene(Main.anaEkranim);
                    Main.anaPencere.setHeight(Main.anaPencere.getHeight());
                    Main.anaPencere.setWidth(Main.anaPencere.getWidth());
                    Main.anaPencere.centerOnScreen();
                } else {
                    Alert yok = new Alert(Alert.AlertType.WARNING);
                    yok.setTitle(" UYARI ");
                    yok.setHeaderText("Giriş başarısız");
                    yok.setContentText("E-posta veya şifre hatalı. Kayıtlı değilseniz önce kayıt olun.");
                    yok.showAndWait();
                }
            }
        } catch (SQLException e) {
            Alert yok = new Alert(Alert.AlertType.WARNING);
            yok.setTitle(" UYARI ");
            yok.setHeaderText("Bağlantı hatası");
            yok.setContentText("Veritabanına bağlanılamadı. Ayarları kontrol edin.");
            yok.showAndWait();
            e.printStackTrace();
        }
    }

    public static void onerilen() throws SQLException {
        try (Connection ignored = DriverManager.getConnection(
                DbSettings.getUrl(), DbSettings.getUser(), DbSettings.getPassword())) {
            // İleride öneri sorguları buraya eklenebilir
        }
    }

    public void kayitOl() {
        Main.anaPencere.setScene(Main.kayitEkrani);
        Main.anaPencere.centerOnScreen();
        Main.anaPencere.setResizable(false);
    }
}
