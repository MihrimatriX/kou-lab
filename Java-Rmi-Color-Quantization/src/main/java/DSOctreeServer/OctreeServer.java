package DSOctreeServer;


import java.awt.image.BufferedImage;
import java.rmi.RemoteException;
import java.rmi.registry.LocateRegistry;
import java.rmi.registry.Registry;
import java.rmi.server.UnicastRemoteObject;


public class OctreeServer extends UnicastRemoteObject implements OctreeServerInterface {

    protected OctreeServer() throws RemoteException {
    }



    public static void main(String[] args) {
        try {
            System.setProperty("java.rmi.server.hostname", "127.0.0.1");
            Registry registry = LocateRegistry.createRegistry(1099);
            OctreeServer server = new OctreeServer();
            registry.rebind("server", server);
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
