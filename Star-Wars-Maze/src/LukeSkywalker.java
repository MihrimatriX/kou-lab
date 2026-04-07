import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;

public class LukeSkywalker extends Karakter
{
    public static BufferedImage Luke;
    public static String DosyaYoluLuke = "src\\Texture\\FinalLukeSkywalker.png";

    public LukeSkywalker() throws IOException
    {
        setCan(3);
        System.out.println("Luke Skywalker Geldi.");
        setHiz(1);//Hızı Normal
        if (Luke == null) {
            Luke = ImageIO.read(new File(DosyaYoluLuke));
        }
        setX(1);
        setY(1);
    }
    
    public LukeSkywalker(int x, int y) throws IOException
    {
        setCan(3);
        System.out.println("Luke Skywalker Geldi.");
        setHiz(1);//Hızı Normal
        if (Luke == null) {
            Luke = ImageIO.read(new File(DosyaYoluLuke));
        }
        setX(x);
        setY(y);
    }
}