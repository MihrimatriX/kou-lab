import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;

public class KyloRen extends Karakter
{
    public static BufferedImage Kylo;
    public static String DosyaYoluKylo = "src\\Texture\\FinalKyloRen.png";

    public KyloRen() throws IOException
    {
        setCan(3);
        setHiz(2);//Kylo Ren 2 Hızlıdır.
        System.out.println("Kylo Ren Geldi...");
        if (Kylo == null) {
            Kylo = ImageIO.read(new File(DosyaYoluKylo));
        }
        setX(1);
        setY(1);
    }
}