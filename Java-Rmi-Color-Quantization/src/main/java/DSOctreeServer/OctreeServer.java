package DSOctreeServer;


import java.io.ObjectInputFilter;
import java.net.InetAddress;
import java.net.ServerSocket;
import java.rmi.RemoteException;
import java.rmi.registry.LocateRegistry;
import java.rmi.registry.Registry;
import java.rmi.server.RMIServerSocketFactory;
import java.rmi.server.UnicastRemoteObject;


public class OctreeServer implements OctreeServerInterface {
    /** Sunucu yalnızca bu bilgisayardan bağlantı kabul eder. */
    private static final RMIServerSocketFactory LOOPBACK =
            port -> new ServerSocket(port, 50, InetAddress.getByName("127.0.0.1"));

    /** İstemciden yalnızca ilkel diziler (int[][]) kabul edilir. */
    private static final ObjectInputFilter FILTER =
            ObjectInputFilter.Config.createFilter("maxdepth=3;maxarray=32768;maxbytes=1073741824;!*");

    // Çöp toplayıcı kaldırmasın diye tutuluyor
    private static Registry registry;
    private static OctreeServer server;


    protected OctreeServer() throws RemoteException {
    }



    public static void main(String[] args) {
        try {
            System.setProperty("java.rmi.server.hostname", "127.0.0.1");
            registry = LocateRegistry.createRegistry(1099, null, LOOPBACK);
            server = new OctreeServer();
            registry.rebind("server", UnicastRemoteObject.exportObject(server, 0, null, LOOPBACK, FILTER));
            System.out.println("========================================");
            System.out.println("Octree Sunucu başlatıldı!");
            System.out.println("Port: 1099");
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

    @Override
    public int[][] getImage(int[][] hugeimage,int TreeDepth) throws RemoteException {
        if (TreeDepth < 2 || TreeDepth > 256) {
            throw new IllegalArgumentException("Renk seviyesi 2-256 arasında olmalı.");
        }
        Level.Level1.setValue(TreeDepth);
        Quantize q = new Quantize();
        int res[][] = q.quantizeImage(hugeimage, q.MAX_RGB);

        return res;
    }

    @Override
    public long getMillis(long millis) throws RemoteException {
        long l = System.currentTimeMillis();
        return millis+l;
    }
}
