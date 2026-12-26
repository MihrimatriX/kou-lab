package DSMedianCutServer;

import ij.ImagePlus;
import ij.process.ImageProcessor;

import javax.imageio.ImageIO;
import java.awt.*;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.ObjectInputFilter;
import java.net.InetAddress;
import java.net.ServerSocket;
import java.rmi.RemoteException;
import java.rmi.registry.LocateRegistry;
import java.rmi.registry.Registry;
import java.rmi.server.RMIServerSocketFactory;
import java.rmi.server.UnicastRemoteObject;

public class MedianCutServer implements MedianCutServerInterface {
    /** Sunucu yalnızca bu bilgisayardan bağlantı kabul eder. */
    private static final RMIServerSocketFactory LOOPBACK =
            port -> new ServerSocket(port, 50, InetAddress.getByName("127.0.0.1"));

    /** İstemciden yalnızca byte dizisi kabul edilir. */
    private static final ObjectInputFilter FILTER =
            ObjectInputFilter.Config.createFilter("maxdepth=2;maxarray=134217728;!*");

    // Çöp toplayıcı kaldırmasın diye tutuluyor
    private static Registry registry;
    private static MedianCutServer server;

    protected MedianCutServer() throws RemoteException {
    }


    public static void main(String[] args) {
        try {
            System.setProperty("java.rmi.server.hostname", "127.0.0.1");
            registry = LocateRegistry.createRegistry(1100, null, LOOPBACK);
            server = new MedianCutServer();
            registry.rebind("server", UnicastRemoteObject.exportObject(server, 0, null, LOOPBACK, FILTER));
            System.out.println("========================================");
            System.out.println("Median Cut Sunucu başlatıldı!");
            System.out.println("Port: 1100");
            System.out.println("Bağlantı için hazır.");
            System.out.println("========================================");
        } catch (RemoteException e) {
            System.err.println("RMI kayıt hatası: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("Beklenmeyen hata: " + e.getMessage());
            e.printStackTrace();
        }
    }


    public byte[] convert(byte[] hugeimage, int TreeDepth) throws RemoteException {
        if (TreeDepth < 2 || TreeDepth > 256) {
            throw new IllegalArgumentException("Renk seviyesi 2-256 arasında olmalı.");
        }

        BufferedImage bufferedImage = createImageFromBytes(hugeimage);
        if (bufferedImage == null) {
            throw new IllegalArgumentException("Resim okunamadı.");
        }

        /*BufferedImage bufferedImage = new BufferedImage(590,393,BufferedImage.TYPE_3BYTE_BGR);
        bufferedImage.setData(Raster.createRaster(bufferedImage.getSampleModel(),new DataBufferByte(hugeimage,hugeimage.length),new Point()));*/


        ImagePlus imp = new ImagePlus("MedianCut",bufferedImage);
        // gri tonlamalı resimlerde pikseller byte[] gelir; MedianCut int[] (RGB) ister
        ImageProcessor ip = imp.getProcessor().convertToRGB();
        ip.snapshot();
        int[] pixels = (int[])ip.getPixels();
        imp.trimProcessor();

        ij.process.MedianCut mc = new ij.process.MedianCut(pixels,bufferedImage.getWidth(), bufferedImage.getHeight());
        Image image = mc.convert(TreeDepth);

        BufferedImage convertedImage = toBufferedImage(image);

        //byte[] converted = ((DataBufferByte) convertedImage.getRaster().getDataBuffer()).getData();

        byte[] converted;
        try (ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
            ImageIO.write(convertedImage, "jpg", baos);
            converted = baos.toByteArray();
        } catch (IOException e) {
            System.err.println("Resim yazma hatası: " + e.getMessage());
            throw new RemoteException("Resim dönüştürme hatası", e);
        }


        return converted;
    }

    @Override
    public long getMillis(long millis) throws RemoteException {
        long l = System.nanoTime();
        return l-millis;
    }

    private static BufferedImage createImageFromBytes(byte[] imageData) {
        ByteArrayInputStream bais = new ByteArrayInputStream(imageData);
        try {
            return ImageIO.read(bais);
        } catch (IOException e) {
            throw new RuntimeException(e);
        }
    }

    public static BufferedImage toBufferedImage(Image img)
    {
        if (img instanceof BufferedImage)
        {
            return (BufferedImage) img;
        }

        // JPEG saydamlık desteklemediği için RGB
        BufferedImage bimage = new BufferedImage(img.getWidth(null), img.getHeight(null), BufferedImage.TYPE_INT_RGB);

        // Draw the image on to the buffered image
        Graphics2D bGr = bimage.createGraphics();
        bGr.drawImage(img, 0, 0, null);
        bGr.dispose();

        // Return the buffered image
        return bimage;
    }

}
