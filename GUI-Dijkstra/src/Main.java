import javax.swing.*;
import java.awt.*;

public class Main {
    public static void main(String[] args) {
        try {
            // Windows sistem temasi bazi ortamlarda ImageIO ile null stream hatasina yol acabiliyor.
            UIManager.setLookAndFeel(UIManager.getCrossPlatformLookAndFeelClassName());
        } catch (Exception e) {
        }
        JFrame j = new JFrame();
        j.setTitle("Gezgin Kargo Sirketi");
        j.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        j.setSize(new Dimension(900, 600));
        j.add(new MainPencere());
        j.setVisible(true);
    }
}