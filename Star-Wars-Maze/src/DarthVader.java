import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;

public class DarthVader extends Karakter
{
    public static BufferedImage Darth;
    public static String DosyaYoluDarth = "src\\Texture\\FinalDartVader.png";

    public DarthVader() throws IOException
    {
        System.out.println("Darth Vader Geldi.");
        setCan(3);
        setHiz(1);//Hızı Normal
        if (Darth == null) {
            Darth = ImageIO.read(new File(DosyaYoluDarth));
        }
        setX(1);
        setY(1);
    }

    public void duvarKir()
    {



        System.out.println("Duvar Kirdim ...:D");
    }
}