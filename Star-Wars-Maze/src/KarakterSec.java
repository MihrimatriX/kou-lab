import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;

public class KarakterSec
{
    public static Karakter SecilenKarakter;

    public KarakterSec() throws IOException
    {
        BufferedReader karakterGiris = new BufferedReader(new FileReader("src\\Texture\\Karakterler.txt"));
        String okunan = "";

        for(String oku; (oku = karakterGiris.readLine())!=null; )
        {
            if (oku.startsWith("Karakter:"))
            {
                String[] cevir = oku.split(",");
                String karakterAdi = cevir[0].split(":")[1];

                if (karakterAdi.startsWith("MasterYoda"))
                {
                    System.out.println("Karakter Yoda");
                    SecilenKarakter = new MasterYoda();
                }
                else if (karakterAdi.startsWith("LukeSkywalker"))
                {
                    System.out.println("Karakter Luke");
                    SecilenKarakter = new LukeSkywalker();
                }
                else if (karakterAdi.startsWith("DarthVader"))
                {
                    System.out.println("Karakter Darth Vader");
                    SecilenKarakter = new DarthVader();
                }
                else if (karakterAdi.startsWith("KyloRen"))
                {
                    System.out.println("Karakter Kylo Ren");
                    SecilenKarakter = new KyloRen();
                }
                else if (karakterAdi.startsWith("Stormtrooper") || karakterAdi.startsWith("StormTrooper"))
                {
                    System.out.println("Karakter Storm Trooper");
                    SecilenKarakter = new StormTrooper();
                }
            }
        }
        
        // Eğer hiçbir karakter seçilmediyse varsayılan olarak Luke Skywalker seç
        if (SecilenKarakter == null)
        {
            System.out.println("Varsayılan karakter: Luke Skywalker");
            SecilenKarakter = new LukeSkywalker();
        }
        
        karakterGiris.close();
        System.out.println("Karakter Secim Gerceklestirildi...");
    }
}