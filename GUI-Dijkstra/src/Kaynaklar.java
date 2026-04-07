import java.io.IOException;
import java.io.InputStream;
import java.net.URL;

/** Classpath uzerindeki /kaynak/*.png — URL veya bayt (ImageIO / URL tabanli ImageIcon zincirinden kacinmak icin). */
public final class Kaynaklar {

    private Kaynaklar() {
    }

    public static URL png(String baseName) {
        String path = "/kaynak/" + baseName + ".png";
        URL u = Kaynaklar.class.getResource(path);
        if (u != null) {
            return u;
        }
        ClassLoader cl = Kaynaklar.class.getClassLoader();
        if (cl != null) {
            return cl.getResource(path.substring(1));
        }
        return null;
    }

    /**
     * PNG icerigini classpath'ten okur. Maven'in target/classes/kaynak altina kopyaladigi dosyalar.
     */
    public static byte[] pngBytes(String baseName) {
        String path = "/kaynak/" + baseName + ".png";
        byte[] fromClass = readAll(Kaynaklar.class.getResourceAsStream(path));
        if (fromClass != null) {
            return fromClass;
        }
        ClassLoader cl = Kaynaklar.class.getClassLoader();
        if (cl != null) {
            return readAll(cl.getResourceAsStream(path.substring(1)));
        }
        return null;
    }

    private static byte[] readAll(InputStream in) {
        if (in == null) {
            return null;
        }
        try (InputStream stream = in) {
            return stream.readAllBytes();
        } catch (IOException e) {
            return null;
        }
    }
}
