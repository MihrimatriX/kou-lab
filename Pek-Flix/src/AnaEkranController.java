import javafx.collections.FXCollections;
import javafx.collections.ObservableList;
import javafx.fxml.FXML;
import javafx.fxml.Initializable;
import javafx.scene.control.Alert;
import javafx.scene.control.TableColumn;
import javafx.scene.control.TableView;
import javafx.scene.control.TextField;
import javafx.scene.control.cell.PropertyValueFactory;

import java.net.URL;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.ResourceBundle;

public class AnaEkranController implements Initializable
{
    @FXML
    private TableView<Films> tablom;
    @FXML
    private TableColumn<Films, String> adCol;
    @FXML
    private TableColumn<Films, String> tipCol;
    @FXML
    private TableColumn<Films, String> turCol;
    @FXML
    private TableColumn<Films, Integer> uzCol;
    @FXML
    private TableColumn<Films, Integer> bolCol;
    @FXML
    private TableColumn<Films, String> evetCol;
    @FXML
    private TableColumn<Films, Integer> nerdeCol;
    @FXML
    private TableColumn<Films, Integer> puani;
    @FXML
    private TextField turTex;
    @FXML
    private TextField isimGir;

    private int izleSure;
    private ObservableList<Films>filmlerim;
    private DbConnection db;

    @Override
    public void initialize(URL url, ResourceBundle resourceBundle)
    {
        db = new DbConnection();
    }

    private void loadDataFromDatabase() throws SQLException
    {
        listele(null, null);
    }

    // sutun: null ise tüm programlar, değilse aranacak sütunun adı (yalnızca koddan gelir)
    private void listele(String sutun, String deger) throws SQLException
    {
        try (Connection conn = db.Connect()) {
            if (conn == null) {
                DbConnection.baglantiUyarisi();
                return;
            }
            filmlerim = FXCollections.observableArrayList(programlar(conn, Main.kullaniciId, sutun, deger));
            bindFilmTable();
        }
    }

    static List<Films> programlar(Connection conn, int kullaniciId, String sutun, String deger) throws SQLException
    {
        List<Films> liste = new ArrayList<>();
        // izlenen: giriş yapan kullanıcının bu programdaki süresi, hiç izlemediyse NULL
        String sorgu = "SELECT program.*, (SELECT MAX(k.izlenmeSure) FROM kullaniciprogram k"
                + " WHERE k.programId = program.programId AND k.kullaniciId = ?) AS izlenen FROM program"
                + (sutun == null ? "" : " WHERE " + sutun + " = ?");
        try (PreparedStatement ps = conn.prepareStatement(sorgu)) {
            ps.setInt(1, kullaniciId);
            if (sutun != null) {
                ps.setString(2, deger);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int izlenen = rs.getInt("izlenen");
                    liste.add(new Films(
                            rs.getInt("programId"),
                            rs.getString(2), // Program Adı
                            rs.getString(3), // Program Tipi
                            rs.getString(4), // Program Turu
                            rs.getInt(5),    // Program Uzunluk
                            rs.getInt(6),    // Program Bölüm Sayısı
                            rs.getInt(7),    // Program Puanı
                            izlenen,         // Program Kalan Yer
                            izlenen > 0 ? "Evet" : "Hayır" // Programı İzleme Durumu
                    ));
                }
            }
        }
        return liste;
    }

    // Kullanıcının bu programdaki süresini günceller; kaydı yoksa ekler
    static void izlendi(Connection conn, int kullaniciId, int programId, int sure) throws SQLException
    {
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE kullaniciprogram SET izlenmeSure = ? WHERE kullaniciId = ? AND programId = ?")) {
            ps.setInt(1, sure);
            ps.setInt(2, kullaniciId);
            ps.setInt(3, programId);
            if (ps.executeUpdate() > 0) {
                return;
            }
        }
        try (PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO kullaniciprogram (kullaniciId, programId, izlenmeSure) VALUES (?, ?, ?)")) {
            ps.setInt(1, kullaniciId);
            ps.setInt(2, programId);
            ps.setInt(3, sure);
            ps.executeUpdate();
        }
    }

    public void anaEkraniGetir() throws SQLException
    {
        loadDataFromDatabase();
    }

    public void cikisYap()
    {
        Alert yok = new Alert(Alert.AlertType.CONFIRMATION);
        yok.setTitle          ("HOSCAKAL"                           );
        yok.setHeaderText     ("Tekrar Gel."                        );
        yok.setContentText    ("Kaldığın Yerden Devam Edebilirsin." );
        yok.showAndWait();
        System.exit(0);
    }

    public void izle() throws SQLException
    {
        Films secilen = tablom.getSelectionModel().getSelectedItem();
        if (secilen == null) {
            Alert sec = new Alert(Alert.AlertType.WARNING);
            sec.setTitle(" UYARI ");
            sec.setHeaderText("Program seçilmedi");
            sec.setContentText("Lütfen önce tablodan izlemek istediğiniz programı seçin.");
            sec.showAndWait();
            return;
        }

        izleSure = 0;

        int random = ( 30 + (int) (Math.random()* 100) );
        izleSure = random;

        Alert yok = new Alert(Alert.AlertType.WARNING);
        yok.setTitle          ("KEYİFLİ SEYİRLER" );
        yok.setHeaderText     ("Program İzleme" );
        yok.setContentText    ("Programı İzlemiş Bulunuyorsunuz." );


        Connection conn = db.Connect();
        if (conn != null) {
            try {
                izlendi(conn, Main.kullaniciId, secilen.getProgramId(), izleSure);
            } finally {
                conn.close();
            }
        } else {
            DbConnection.baglantiUyarisi();
            return;
        }
        secilen.kalanProperty().set(izleSure);
        secilen.izledimProperty().set("Evet");
        yok.showAndWait();
        System.out.println("Seçilen Film Izlendi.");
    }

    public void isimArama() throws SQLException {
        listele("programAdi", isimGir.getText());
    }

    public void turArama() throws SQLException {
        listele("programTuru", turTex.getText());
    }

    private void bindFilmTable() {
        adCol.setCellValueFactory(new PropertyValueFactory<>("adi"));
        tipCol.setCellValueFactory(new PropertyValueFactory<>("tipi"));
        turCol.setCellValueFactory(new PropertyValueFactory<>("tur"));
        uzCol.setCellValueFactory(new PropertyValueFactory<>("sure"));
        bolCol.setCellValueFactory(new PropertyValueFactory<>("bSayi"));
        puani.setCellValueFactory(new PropertyValueFactory<>("puani"));
        nerdeCol.setCellValueFactory(new PropertyValueFactory<>("kalan"));
        evetCol.setCellValueFactory(new PropertyValueFactory<>("izledim"));
        tablom.setItems(null);
        tablom.setItems(filmlerim);
    }
}