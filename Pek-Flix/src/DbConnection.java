import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

import javafx.scene.control.Alert;

public class DbConnection
{
    public Connection Connect()
    {
        String url  = DbSettings.getUrl();
        String user = DbSettings.getUser();
        String pswd = DbSettings.getPassword();

        try
        {
            Connection conn = DriverManager.getConnection(url, user, pswd);
            return conn;
        }
        catch (SQLException e)
        {
            Logger.getLogger(DbConnection.class.getName()).log(Level.SEVERE, null, e);
        }
        return null;
    }

    public static void baglantiUyarisi()
    {
        Alert yok = new Alert(Alert.AlertType.WARNING);
        yok.setTitle(" UYARI ");
        yok.setHeaderText("Bağlantı hatası");
        yok.setContentText("Veritabanına bağlanılamadı. MySQL'in çalıştığını ve db.properties ayarlarını kontrol edin.");
        yok.showAndWait();
    }
}
