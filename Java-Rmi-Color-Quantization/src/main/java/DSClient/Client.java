package DSClient;

import DSMedianCutServer.MedianCutServerInterface;
import DSOctreeServer.ImageOperations;
import DSOctreeServer.OctreeServerInterface;

import javax.imageio.ImageIO;
import javax.swing.*;
import javax.swing.filechooser.FileSystemView;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.io.ObjectInputFilter;
import java.rmi.NotBoundException;
import java.rmi.RemoteException;
import java.rmi.registry.LocateRegistry;
import java.rmi.registry.Registry;

public class Client {
    private JPanel mainPanel;
    private JButton upload;
    Object[] options = {"8", "16",
            "32","64","128","256"};

    public Client() {
        initComponents();
        upload.addActionListener(new ActionListener() {
            public void actionPerformed(ActionEvent e) {
                JFileChooser jFileChooser = new JFileChooser(FileSystemView.getFileSystemView());
                int r = jFileChooser.showDialog(null,"OK");

                if(r == JFileChooser.APPROVE_OPTION){
                    int n = JOptionPane.showOptionDialog(mainPanel,
                            "Renk seviyesini seçin.",
                            "Dialog",
                            JOptionPane.YES_NO_CANCEL_OPTION,
                            JOptionPane.QUESTION_MESSAGE,
                            null,
                            options,
                            options[2]);
                    
                    // Kullanıcı iptal ederse işlemi durdur
                    if (n == JOptionPane.CLOSED_OPTION || n < 0) {
                        return;
                    }
                    
                    File file = jFileChooser.getSelectedFile().getAbsoluteFile();
                    int colorLevel = Integer.parseInt(options[n].toString());
                    
                    // Her iki sunucuya paralel bağlan
                    connectOctreeServer(file, colorLevel);
                    connectMedianCutServer(file, colorLevel);

                }
            }
        });
    }

    /**
     * Arayüzü kurar. Client.form yalnızca IntelliJ derleyicisiyle koda dönüştüğü için
     * bileşenler burada oluşturulur (Maven derlemesinde null kalıyorlardı).
     */
    private void initComponents() {
        mainPanel = new JPanel(new GridLayout(1, 1));
        upload = new JButton("Upload");
        Dimension size = upload.getPreferredSize();
        upload.setPreferredSize(new Dimension(Math.max(50, size.width), Math.max(50, size.height)));
        mainPanel.add(upload);
    }

    public static void main(String[] args) throws IOException {
        // Sunucudan gelen nesnelerde yalnızca RMI'nin ihtiyaç duyduğu sınıflara izin ver
        ObjectInputFilter.Config.setSerialFilter(ObjectInputFilter.Config.createFilter(
                "maxdepth=20;java.lang.*;java.lang.reflect.*;java.util.*;java.io.*;java.rmi.**;sun.rmi.**;jdk.proxy*;"
                        + "javax.imageio.*;DSOctreeServer.*;DSMedianCutServer.*;!*"));
        JFrame jFrame = new JFrame("App");
        jFrame.setContentPane(new Client().mainPanel);
        jFrame.setLocationRelativeTo(null);
        jFrame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        jFrame.pack();
        jFrame.setVisible(true);
    }


    private void connectOctreeServer(File file, int colorLevel) {
        try {
            long startTime = System.nanoTime();
            Registry registry = LocateRegistry.getRegistry("127.0.0.1", 1099);
            OctreeServerInterface server = (OctreeServerInterface) registry.lookup("server");
            System.out.println("Octree sunucuya bağlandı.");

            BufferedImage sourceImage = ImageIO.read(file);
            if (sourceImage == null) {
                showError("Geçersiz resim dosyası seçildi.");
                return;
            }

            ImageOperations imageOps = new ImageOperations();
            int[][] imageArray = imageOps.convertTo2DUsingGetRGB(sourceImage);
            int[][] quantizedImage = server.getImage(imageArray, colorLevel);

            BufferedImage resultImage = imageOps.writeImage(
                quantizedImage.length, 
                quantizedImage[0].length, 
                quantizedImage
            );
            resultImage = rotateClockwise90(resultImage);

            long elapsedTime = (System.nanoTime() - startTime) / 1_000_000;
            System.out.println("Octree dönüşümü tamamlandı: " + elapsedTime + "ms");

            showResult(resultImage, "Octree Server", elapsedTime);

        } catch (NotBoundException e) {
            showError("Octree sunucu kayıtlı değil. Lütfen sunucuyu başlatın.");
            System.err.println("NotBoundException: " + e.getMessage());
        } catch (RemoteException e) {
            showError("Octree sunucuya bağlanılamadı. Lütfen sunucunun çalıştığından emin olun.");
            System.err.println("RemoteException: " + e.getMessage());
            e.printStackTrace();
        } catch (IOException e) {
            showError("Resim dosyası okunamadı: " + e.getMessage());
            System.err.println("IOException: " + e.getMessage());
        } catch (Exception e) {
            showError("Beklenmeyen hata: " + e.getMessage());
            System.err.println("Exception: " + e.getMessage());
            e.printStackTrace();
        }
    }

    private void connectMedianCutServer(File file, int colorLevel) {
        try {
            long startTime = System.nanoTime();
            Registry registry = LocateRegistry.getRegistry("127.0.0.1", 1100);
            MedianCutServerInterface server = (MedianCutServerInterface) registry.lookup("server");
            System.out.println("Median Cut sunucuya bağlandı.");

            BufferedImage sourceImage = ImageIO.read(file);
            if (sourceImage == null) {
                showError("Geçersiz resim dosyası seçildi.");
                return;
            }

            // BufferedImage'i byte array'e çevir
            byte[] imageBytes;
            try (ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
                // JPEG saydamlık desteklemez; PNG/GIF dosyaları da yazılabilsin
                ImageIO.write(toRgb(sourceImage), "jpg", baos);
                imageBytes = baos.toByteArray();
            }

            // Sunucudan dönüştürülmüş resmi al
            byte[] convertedBytes = server.convert(imageBytes, colorLevel);

            // Byte array'i BufferedImage'e çevir
            BufferedImage resultImage;
            try (ByteArrayInputStream bais = new ByteArrayInputStream(convertedBytes)) {
                resultImage = ImageIO.read(bais);
            }

            if (resultImage == null) {
                showError("Sunucudan dönen resim okunamadı.");
                return;
            }

            long elapsedTime = (System.nanoTime() - startTime) / 1_000_000;
            System.out.println("Median Cut dönüşümü tamamlandı: " + elapsedTime + "ms");

            showResult(resultImage, "Median Cut Server", elapsedTime);

        } catch (NotBoundException e) {
            showError("Median Cut sunucu kayıtlı değil. Lütfen sunucuyu başlatın.");
            System.err.println("NotBoundException: " + e.getMessage());
        } catch (RemoteException e) {
            showError("Median Cut sunucuya bağlanılamadı. Lütfen sunucunun çalıştığından emin olun.");
            System.err.println("RemoteException: " + e.getMessage());
            e.printStackTrace();
        } catch (IOException e) {
            showError("Resim dosyası okunamadı veya yazılamadı: " + e.getMessage());
            System.err.println("IOException: " + e.getMessage());
        } catch (Exception e) {
            showError("Beklenmeyen hata: " + e.getMessage());
            System.err.println("Exception: " + e.getMessage());
            e.printStackTrace();
        }
    }

    /**
     * Resmi saydamlık içermeyen RGB biçimine çevirir
     */
    private static BufferedImage toRgb(BufferedImage src) {
        BufferedImage dest = new BufferedImage(src.getWidth(), src.getHeight(), BufferedImage.TYPE_INT_RGB);
        Graphics2D graphics2D = dest.createGraphics();
        graphics2D.drawImage(src, 0, 0, Color.WHITE, null);
        graphics2D.dispose();
        return dest;
    }

    /**
     * Resmi saat yönünde 90 derece döndürür
     */
    private static BufferedImage rotateClockwise90(BufferedImage src) {
        int width = src.getWidth();
        int height = src.getHeight();

        BufferedImage dest = new BufferedImage(height, width, src.getType());

        Graphics2D graphics2D = dest.createGraphics();
        try {
            // Anti-aliasing için rendering hints ayarla
            graphics2D.setRenderingHint(RenderingHints.KEY_INTERPOLATION, 
                RenderingHints.VALUE_INTERPOLATION_BILINEAR);
            graphics2D.setRenderingHint(RenderingHints.KEY_RENDERING, 
                RenderingHints.VALUE_RENDER_QUALITY);
            
            graphics2D.translate((height - width) / 2, (height - width) / 2);
            graphics2D.rotate(Math.PI / 2, height / 2.0, width / 2.0);
            graphics2D.drawRenderedImage(src, null);
        } finally {
            graphics2D.dispose();
        }

        return dest;
    }

    /**
     * Sonuç resmini dialog'da gösterir
     */
    private void showResult(BufferedImage image, String serverName, long elapsedTime) {
        ImageIcon icon = new ImageIcon(image);
        JLabel label = new JLabel(icon);
        label.setText(serverName + ": " + elapsedTime + "ms");
        label.setHorizontalTextPosition(JLabel.CENTER);
        label.setVerticalTextPosition(JLabel.BOTTOM);
        JOptionPane.showMessageDialog(mainPanel, label, "İşlem Tamamlandı", 
            JOptionPane.INFORMATION_MESSAGE);
    }

    /**
     * Hata mesajını dialog'da gösterir
     */
    private void showError(String message) {
        JOptionPane.showMessageDialog(mainPanel, message, "Hata", 
            JOptionPane.ERROR_MESSAGE);
    }

}
