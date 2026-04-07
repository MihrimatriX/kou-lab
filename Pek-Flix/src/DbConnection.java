import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DbConnection
{
    public Connection Connect()
    {
        String url  = DbSettings.getUrl();
        String user = DbSettings.getUser();
        String pswd = DbSettings.getPassword();

        try
        {
            Class.forName("com.mysql.jdbc.Driver");
            Connection conn = DriverManager.getConnection(url, user, pswd);
            return conn;
        }
        catch (ClassNotFoundException | SQLException e)
        {
            Logger.getLogger(DbConnection.class.getName()).log(Level.SEVERE, null, e);
            e.printStackTrace();
        }
        return null;
    }
}
