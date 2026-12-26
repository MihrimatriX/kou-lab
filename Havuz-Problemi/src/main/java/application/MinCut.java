package application;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedList;
import java.util.Queue;
import java.util.StringJoiner;

import org.graphstream.graph.Edge;
import org.graphstream.graph.Graph;

/**
 * Minimum kesit (Min Cut) problemi için Ford-Fulkerson algoritması kullanır
 * https://www.geeksforgeeks.org/minimum-cut-in-a-directed-graph/
 */
public class MinCut {
	
    /**
     * BFS ile kaynak ve hedef düğümler arasında yol olup olmadığını kontrol eder
     * @param rGraph Residual graph matrisi
     * @param s Kaynak düğüm
     * @param t Hedef düğüm
     * @param parent Yol bilgisini tutan dizi
     * @return Yol varsa true, yoksa false
     */
    private static boolean bfs(int[][] rGraph, int s, int t, int[] parent) { 
          
        // Ziyaret edilen noktalar icin true gezilmeyen yerler icin false degerini tutan dizi  
        boolean[] visited = new boolean[rGraph.length]; 
           
        
        // Bir kuyruk oluşturulup, baslangic noktasi kuyruga eklendi
        Queue<Integer> q = new LinkedList<Integer>(); 
        q.add(s); 
        visited[s] = true; 
        parent[s] = -1; 
          
        // BFS dongusu baslatiliyor     
        while (!q.isEmpty()) { 
            int v = q.poll(); 
            for (int i = 0; i < rGraph.length; i++) { 
                if (rGraph[v][i] > 0 && !visited[i]) { 
                    q.offer(i); 
                    visited[i] = true; 
                    parent[i] = v; 
                } 
            } 
        } 
          
     // Eger olusturulan dinamik grafta baslangic noktasindan bitis noktasina varilabiliyorsa
     // true degeri dondurulur
        return (visited[t] == true); 
    } 
      
    /**
     * DFS ile kaynak düğümden erişilebilen tüm düğümleri işaretler
     * @param rGraph Residual graph matrisi
     * @param s Kaynak düğüm
     * @param visited Ziyaret edilen düğümleri tutan dizi
     */
    private static void dfs(int[][] rGraph, int s, boolean[] visited) { 
        visited[s] = true; 
        for (int i = 0; i < rGraph.length; i++) { 
            if (rGraph[s][i] > 0 && !visited[i]) { 
                dfs(rGraph, i, visited); 
            } 
        } 
    }
    
    /**
     * Minimum kesit (Min Cut) metodunu çalıştırır
     * @param graph Grafın kapasite matrisi
     * @param s Kaynak düğüm
     * @param t Hedef düğüm
     * @return Minimum kesit kenarları ("0-1, 2-3" biçiminde)
     */
    public String minCutMethod(int[][] graph, int s, int t) { 
        int[][] rGraph = new int[graph.length][graph.length];  
        
        // Residual graph oluştur
        for (int i = 0; i < graph.length; i++) { 
            System.arraycopy(graph[i], 0, rGraph[i], 0, graph.length);
        } 
  
        int[] parent = new int[graph.length];  
          
        // Maksimum akışı bul
        while (bfs(rGraph, s, t, parent)) { 
            int pathFlow = Integer.MAX_VALUE;          
            for (int v = t; v != s; v = parent[v]) { 
                int u = parent[v]; 
                pathFlow = Math.min(pathFlow, rGraph[u][v]); 
            } 
              
            // Residual kapasiteleri güncelle
            for (int v = t; v != s; v = parent[v]) { 
                int u = parent[v]; 
                rGraph[u][v] -= pathFlow; 
                rGraph[v][u] += pathFlow; 
            } 
        } 
          
        // Kaynak düğümden erişilebilen düğümleri bul
        boolean[] isVisited = new boolean[graph.length];      
        dfs(rGraph, s, isVisited); 
          
        // Minimum kesit kenarlarını işaretle
        return markMinCutEdges(graph, isVisited); 
    }
    
    /**
     * Minimum kesit kenarlarını görsel olarak işaretler
     */
    private String markMinCutEdges(int[][] graph, boolean[] isVisited) {
        StringJoiner edges = new StringJoiner(", ");
        Graph graphInstance = FirstPageController.getGraph();
        ArrayList<EdgeInfo> edgeList = FirstPageController.getEdgeList();
        
        for (int i = 0; i < graph.length; i++) { 
            for (int j = 0; j < graph.length; j++) { 
                if (graph[i][j] > 0 && isVisited[i] && !isVisited[j]) { 
                    System.out.println(i + " - " + j);
                    edges.add(i + "-" + j);
                    updateEdgeStyle(graphInstance, edgeList, i, j, Constants.COLOR_EDGE_MIN_CUT);
                } 
            } 
        }
        return edges.toString();
    }
    
    /**
     * Kenar stilini günceller
     */
    private void updateEdgeStyle(Graph graph, ArrayList<EdgeInfo> edgeList, int from, int to, String color) {
        Iterator<Edge> edgeIterator = graph.edges().iterator();
        while (edgeIterator.hasNext()) {
            Edge edge = edgeIterator.next();
            int id = edge.getIndex();
            if (id < edgeList.size() && 
                Integer.parseInt(edgeList.get(id).getFirstNd()) == from && 
                Integer.parseInt(edgeList.get(id).getSecondNd()) == to) {
                edge.setAttribute("ui.style", "fill-color: " + color + ";");
                edge.setAttribute("ui.label", edgeList.get(id).getCapacity());
            }
        }
    } 
    
}
