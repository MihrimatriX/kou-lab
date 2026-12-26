import javafx.fxml.FXML;
import javafx.scene.control.Alert;
import javafx.scene.control.DatePicker;
import javafx.scene.control.TextField;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.time.format.DateTimeFormatter;

public class KayitController {
    @FXML
    private TextField kullaniciText;
    @FXML
    private TextField epostaText;
    @FXML
    private TextField sifreText;
    @FXML
    private DatePicker dogumTarihText;

    private String ad;
    private String eposta;
    private String sifre;
    private String dogum;

    static Connection connect;

    public void kayitOl() throws SQLException {
        if (dogumTarihText.getValue() == null
                || kullaniciText.getText().trim().isEmpty()
                || epostaText.getText().trim().isEmpty()
                || sifreText.getText().trim().isEmpty()) {
            Alert uyari = new Alert(Alert.AlertType.WARNING);
            uyari.setTitle(" UYARI ");
            uyari.setHeaderText("Birşeyleri Eksik Doldurdun.");
            uyari.setContentText("Lütfen Tüm Alanları Doldurun.");
            uyari.showAndWait();
        } else {
            ad = kullaniciText.getText().trim();
            eposta = epostaText.getText().trim();
            sifre = sifreText.getText();
            dogum = dogumTarihText.getValue().format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));

            try {
                DBKontrol();
            } catch (SQLException e) {
                e.printStackTrace();
                DbConnection.baglantiUyarisi();
                return;
            }

            String sql = "INSERT INTO `kullanici` (`kullaniciAdi`, `kullaniciPosta`, `kullaniciSifre`, `dogumTarih`) VALUES (?, ?, ?, ?)";
            try (PreparedStatement stmt = connect.prepareStatement(sql)) {
                stmt.setString(1, ad);
                stmt.setString(2, eposta);
                stmt.setString(3, PasswordHash.hash(sifre));
                stmt.setString(4, dogum);
                stmt.executeUpdate();
            } catch (SQLException throwables) {
                throwables.printStackTrace();
                Alert err = new Alert(Alert.AlertType.ERROR);
                err.setTitle("Hata");
                err.setHeaderText("Kayıt oluşturulamadı");
                err.setContentText("Veritabanı hatası veya yinelenen kayıt olabilir.");
                err.showAndWait();
                return;
            } finally {
                if (connect != null && !connect.isClosed()) {
                    connect.close();
                }
            }

            Alert uyari = new Alert(Alert.AlertType.INFORMATION);
            uyari.setTitle(" BILGI ");
            uyari.setHeaderText("Bu bir bilgilendirme penceresidir.");
            uyari.setContentText("Yeni kayıt başarıyla oluşturuldu.");
            uyari.showAndWait();
        }
    }

    public void DBKontrol() throws SQLException {
        connect = DriverManager.getConnection(DbSettings.getUrl(), DbSettings.getUser(), DbSettings.getPassword());
    }

    public void giriseGit() {
        Main.anaPencere.setScene(Main.girisEkrani);
        Main.anaPencere.centerOnScreen();
        Main.anaPencere.setResizable(false);
    }
}
