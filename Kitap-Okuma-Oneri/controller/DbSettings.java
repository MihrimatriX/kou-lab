package controller;

import java.io.File;
import java.io.IOException;
import java.io.Reader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.Properties;

/**
 * Veritabanı ayarları: önce KITAP_DB_URL / KITAP_DB_USER / KITAP_DB_PASSWORD ortam değişkenleri,
 * yoksa programın yanındaki db.properties dosyası, o da yoksa varsayılanlar.
 */
public final class DbSettings {

    private static final Properties AYAR = load();

    private DbSettings() {
    }

    public static String getUrl() {
        return env("KITAP_DB_URL", "jdbc:mysql://" + AYAR.getProperty("db.host", "127.0.0.1") + ":"
                + AYAR.getProperty("db.port", "3306") + "/" + AYAR.getProperty("db.name", "kitap")
                + "?useUnicode=true&characterEncoding=UTF-8");
    }

    public static String getUser() {
        return env("KITAP_DB_USER", AYAR.getProperty("db.user", "kou"));
    }

    public static String getPassword() {
        String p = System.getenv("KITAP_DB_PASSWORD");
        return p != null ? p : AYAR.getProperty("db.password", "kou_lab");
    }

    private static String env(String key, String fallback) {
        String v = System.getenv(key);
        return v != null && !v.isBlank() ? v.trim() : fallback.trim();
    }

    private static Properties load() {
        Properties p = new Properties();
        File file = new File("db.properties");
        String exe = System.getProperty("jpackage.app-path");
        if (!file.isFile() && exe != null) {
            // exe başka bir klasörden başlatıldıysa dosyayı exe'nin yanında ara
            file = new File(new File(exe).getParentFile(), "db.properties");
        }
        if (file.isFile()) {
            try (Reader r = Files.newBufferedReader(file.toPath(), StandardCharsets.UTF_8)) {
                p.load(r);
            } catch (IOException e) {
                System.err.println("db.properties okunamadı: " + e.getMessage());
            }
        }
        return p;
    }
}
