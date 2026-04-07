/**
 * Veritabanı bağlantısı ortam değişkenleri veya varsayılanlar ile yapılır.
 * Hassas bilgileri repoya koymamak için PEKFLIX_DB_* değişkenlerini kullanın.
 */
public final class DbSettings {
    private DbSettings() {
    }

    public static String getUrl() {
        String u = System.getenv("PEKFLIX_DB_URL");
        return (u != null && !u.isBlank()) ? u.trim() : "jdbc:mysql://localhost:3308/pekflix";
    }

    public static String getUser() {
        String u = System.getenv("PEKFLIX_DB_USER");
        return (u != null && !u.isBlank()) ? u.trim() : "root";
    }

    public static String getPassword() {
        String p = System.getenv("PEKFLIX_DB_PASSWORD");
        return p != null ? p : "";
    }
}
