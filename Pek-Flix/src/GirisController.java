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

        String sql = "SELECT kullaniciId, kullaniciSifre FROM kullanici WHERE kullaniciPosta = ?";
        try (Connection connection = DriverManager.getConnection(
                DbSettings.getUrl(), DbSettings.getUser(), DbSettings.getPassword());
             PreparedStatement pst = connection.prepareStatement(sql)) {
            pst.setString(1, kullaniciAd);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next() && PasswordHash.verify(sifre, rs.getString("kullaniciSifre"))) {
                    if (!PasswordHash.isHashed(rs.getString("kullaniciSifre"))) {
                        sifreyiOzetle(connection, rs.getInt("kullaniciId"), sifre);
                    }
                    Main.kullaniciId = rs.getInt("kullaniciId");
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
            e.printStackTrace();
            DbConnection.baglantiUyarisi();
        }
    }

    // eski düz metin şifreyi özetle değiştirir
    private static void sifreyiOzetle(Connection connection, int id, String sifre) throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement(
                "UPDATE kullanici SET kullaniciSifre = ? WHERE kullaniciId = ?")) {
            ps.setString(1, PasswordHash.hash(sifre));
            ps.setInt(2, id);
            ps.executeUpdate();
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
