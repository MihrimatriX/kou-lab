package prolab1.pkg3;

import java.awt.Font;
import java.util.Enumeration;
import java.util.Locale;

import javax.swing.UIManager;
import javax.swing.plaf.FontUIResource;

public class ProLab13 {

    private static void installTurkishUiDefaults() {
        Locale.setDefault(Locale.forLanguageTag("tr-TR"));
        try {
            for (UIManager.LookAndFeelInfo info : UIManager.getInstalledLookAndFeels()) {
                if ("Nimbus".equals(info.getName())) {
                    UIManager.setLookAndFeel(info.getClassName());
                    break;
                }
            }
        } catch (Exception ignored) {
            // Varsayılan görünüm
        }
        Font base = chooseUiFont();
        Enumeration<Object> keys = UIManager.getDefaults().keys();
        while (keys.hasMoreElements()) {
            Object key = keys.nextElement();
            Object value = UIManager.get(key);
            if (value instanceof FontUIResource) {
                UIManager.put(key, new FontUIResource(base));
            }
        }
    }

    private static Font chooseUiFont() {
        String[] names = { "Segoe UI", "Arial Unicode MS", Font.SANS_SERIF };
        for (String name : names) {
            Font f = new Font(name, Font.PLAIN, 13);
            if (f.canDisplay('ğ') && f.canDisplay('ş') && f.canDisplay('İ') && f.canDisplay('ı')) {
                return f;
            }
        }
        return new Font(Font.SANS_SERIF, Font.PLAIN, 13);
    }

    public static void main(String[] args) {
        System.setProperty("file.encoding", "UTF-8");
        installTurkishUiDefaults();
        java.awt.EventQueue.invokeLater(() -> new KullaniciGiris().setVisible(true));
    }
}
