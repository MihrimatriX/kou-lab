package application;

/**
 * Uygulama genelinde kullanılan sabit değerler
 */
public final class Constants {
    
    private Constants() {
        // Utility sınıfı - örnek oluşturulamaz
    }
    
    // UI Boyutları
    public static final int WINDOW_WIDTH = 600;
    public static final int WINDOW_HEIGHT = 500;
    
    // Graf boyut limitleri
    public static final int MAX_NODES = 20;
    public static final int MAX_GRAPH_SIZE = 20;
    
    // Renk tanımları (RGB)
    public static final String COLOR_SOURCE_SINK = "rgb(0,100,255)";
    public static final String COLOR_EDGE_DEFAULT = "rgb(255, 242, 0)";
    public static final String COLOR_EDGE_SATURATED = "rgb(255,0,0)";
    public static final String COLOR_EDGE_MIN_CUT = "rgb(143, 99, 149)";
    
    // Mesajlar
    public static final String MSG_ENTER_MUSLUK_COUNT = "Lutfen Musluk Sayisini Giriniz!";
    public static final String MSG_GENERATING_GRAPH = "Generating Graph..";
}

