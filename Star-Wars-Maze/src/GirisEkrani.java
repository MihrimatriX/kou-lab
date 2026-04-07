import java.awt.Color;
import java.awt.Graphics;
import java.awt.event.KeyEvent;
import java.awt.event.KeyListener;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.imageio.ImageIO;
import javax.swing.JFrame;
import javazoom.jl.decoder.JavaLayerException;

public class GirisEkrani extends JFrame
{
    public BufferedImage Yer;
    public BufferedImage Duvar;
    public BufferedImage CanBar;

    private final List<Integer> yol = new ArrayList<Integer>();

    public GirisEkrani() throws IOException, FileNotFoundException, JavaLayerException
    {
        KarakterSec secim = new KarakterSec();

        Duvar = ImageIO.read(new File("src\\Texture\\Duvar.png"));
        Yer = ImageIO.read(new File("src\\Texture\\Yol.png"));
        CanBar = ImageIO.read(new File("src\\Texture\\Can.png"));

        setTitle("        <<<<<<<<<<<<<<   Star Wars Maze    >>>>>>>>>>>>>>>>");
        setSize(710, 750);
        setLocationRelativeTo(null);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setBackground(Color.GRAY);
        setResizable(false);
        
        // KeyListener ekle
        setFocusable(true);
        requestFocusInWindow();
        addKeyListener(new KeyListener() {
            @Override
            public void keyTyped(KeyEvent e) {}
            
            @Override
            public void keyPressed(KeyEvent e) {
                processKeyEvent(e);
            }
            
            @Override
            public void keyReleased(KeyEvent e) {}
        });
        
        HaritaCizim harita = new HaritaCizim();

        SesFX ses = new SesFX();
       //ses.sesCal();//TODO SES ÇALMAK İÇİN BUNU AÇMAN YETERLİ.....

        harita.HaritaCiz();
        System.out.println("Harita Okundu Ve Uretildi ....");

        //KısaYolBul.araYol(HaritaCizim.Labirent, 1, 1,yol);
        //System.out.println(yol);
    }

    public String karsilayanYazi = "GURCAN - AFU PRESENTS"; //Karşilama Ekrani Olsun....

    public void paint(Graphics g)
    {
        super.paint(g);
        g.translate(5, 25);
        g.setColor(Color.BLACK);

        // Kalan canı karakterden al
        int KalanCan = (KarakterSec.SecilenKarakter != null) ? KarakterSec.SecilenKarakter.getCan() : 3;
        g.drawString(": KALAN HAKKINIZ :", 30,590);

        for (int i=0; i < KalanCan; i++)
        {
            g.drawImage(CanBar,30+(50*i),600,null);
        }

        // Labirent çiz
        for (int i = 0; i < HaritaCizim.Labirent.length; i++)
        {
            for (int j = 0; j < HaritaCizim.Labirent[0].length; j++)
            {
                /**
                 *      0 = Duvar
                 *      1 = Yol
                 */
                if (HaritaCizim.Labirent[i][j] == 0)
                {
                    g.drawImage(Duvar, (50 * j),(50 * i),null);
                }
                else
                {
                    g.drawImage(Yer, (50 * j),(50 * i),null);
                }
            }
        }
        
        // Karakter görüntüsünü çiz
        if (KarakterSec.SecilenKarakter != null)
        {
            BufferedImage karakterResmi = null;
            if (KarakterSec.SecilenKarakter instanceof LukeSkywalker)
            {
                karakterResmi = LukeSkywalker.Luke;
            }
            else if (KarakterSec.SecilenKarakter instanceof DarthVader)
            {
                karakterResmi = DarthVader.Darth;
            }
            else if (KarakterSec.SecilenKarakter instanceof MasterYoda)
            {
                karakterResmi = MasterYoda.Yoda;
            }
            else if (KarakterSec.SecilenKarakter instanceof KyloRen)
            {
                karakterResmi = KyloRen.Kylo;
            }
            else if (KarakterSec.SecilenKarakter instanceof StormTrooper)
            {
                karakterResmi = StormTrooper.Storm;
            }
            
            if (karakterResmi != null)
            {
                int karakterX = KarakterSec.SecilenKarakter.getX();
                int karakterY = KarakterSec.SecilenKarakter.getY();
                // Labirent sınırları içinde mi kontrol et
                if (karakterX >= 0 && karakterX < HaritaCizim.Labirent[0].length &&
                    karakterY >= 0 && karakterY < HaritaCizim.Labirent.length)
                {
                    g.drawImage(karakterResmi, (50 * karakterX), (50 * karakterY), 50, 50, null);
                }
            }
        }
    }

    protected void processKeyEvent(KeyEvent tus)//TUŞ KOMBİNASYONLARI
    {
        if (tus.getID() != KeyEvent.KEY_PRESSED)
        {
            return;
        }
        
        if (KarakterSec.SecilenKarakter == null)
        {
            return;
        }
        
        int karakterX = KarakterSec.SecilenKarakter.getX();
        int karakterY = KarakterSec.SecilenKarakter.getY();
        int yeniX = karakterX;
        int yeniY = karakterY;
        
        if (tus.getKeyCode() == KeyEvent.VK_RIGHT)
        {
            yeniX = karakterX + 1;
        }
        else if (tus.getKeyCode() == KeyEvent.VK_LEFT)
        {
            yeniX = karakterX - 1;
        }
        else if (tus.getKeyCode() == KeyEvent.VK_UP)
        {
            yeniY = karakterY - 1;
        }
        else if (tus.getKeyCode() == KeyEvent.VK_DOWN)
        {
            yeniY = karakterY + 1;
        }
        
        // Labirent sınırları içinde mi ve yol mu kontrol et
        if (yeniX >= 0 && yeniX < HaritaCizim.Labirent[0].length &&
            yeniY >= 0 && yeniY < HaritaCizim.Labirent.length &&
            HaritaCizim.Labirent[yeniY][yeniX] == 1)
        {
            KarakterSec.SecilenKarakter.setLocation(yeniX, yeniY);
            repaint();
        }
    }
}