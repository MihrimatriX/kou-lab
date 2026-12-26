package application;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedList;

import org.graphstream.graph.Edge;
import org.graphstream.graph.Graph;

/**
 * Maksimum akış (Max Flow) problemi için Ford-Fulkerson algoritması
 * https://www.geeksforgeeks.org/ford-fulkerson-algorithm-for-maximum-flow-problem/
 */
public class MaxFlow {
	
	private static int[][] resultGraph = new int[Constants.MAX_GRAPH_SIZE][Constants.MAX_GRAPH_SIZE];
    
    /**
     * BFS ile kaynak ve hedef düğümler arasında yol olup olmadığını kontrol eder
     * @param rGraph Residual graph matrisi
     * @param s Kaynak düğüm
     * @param t Hedef düğüm
     * @param parent Yol bilgisini tutan dizi
     * @param V Düğüm sayısı
     * @return Yol varsa true, yoksa false
     */
    private boolean bfs(int[][] rGraph, int s, int t, int[] parent, int V) {
        boolean[] visited = new boolean[V];
        LinkedList<Integer> queue = new LinkedList<>();
        
        queue.add(s);
        visited[s] = true;
        parent[s] = -1;
  
        while (!queue.isEmpty()) {
            int u = queue.poll();
            for (int v = 0; v < V; v++) {
                if (!visited[v] && rGraph[u][v] > 0) {
                    queue.add(v);
                    parent[v] = u;
                    visited[v] = true;
                }
            }
        }
  
        return visited[t];
    }
    
    /**
     * Maksimum akışı hesaplar
     * @param graph Grafın kapasite matrisi
     * @param s Kaynak düğüm
     * @param t Hedef düğüm
     * @param V Düğüm sayısı
     * @return Maksimum akış değeri
     */
    public int fordFulkerson(int[][] graph, int s, int t, int V) {
        // Residual graph oluştur
        int[][] rGraph = new int[V][V];
        for (int u = 0; u < V; u++) {
            System.arraycopy(graph[u], 0, rGraph[u], 0, V);
        }
  
        int[] parent = new int[V];
        int maxFlow = 0;
  
        // Kaynak ve hedef arasında yol varken devam et
        while (bfs(rGraph, s, t, parent, V)) {
            // BFS ile bulunan yol üzerindeki minimum kapasiteyi bul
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
  
            System.out.println("path_flow: " + pathFlow);
            maxFlow += pathFlow;
        }
        
        resultGraph = rGraph;
        
        // Grafi görsel olarak güncelle
        updateGraphVisualization(V);
        
        return maxFlow;
    }
    
    /**
     * Graf görselleştirmesini günceller (akış bilgilerini gösterir)
     */
    private void updateGraphVisualization(int nodeCount) {
        Graph graph = FirstPageController.getGraph();
        int[][] graphFinal = FirstPageController.getGraphFinal();
        ArrayList<EdgeInfo> edgeList = FirstPageController.getEdgeList();
        
        // Kenar etiketlerini güncelle (akış / kapasite)
        updateEdgeLabels(graph, graphFinal, edgeList, nodeCount);
        
        // Doymuş kenarları işaretle
        markSaturatedEdges(graph, graphFinal, edgeList, nodeCount);
    }
    
    /**
     * Kenar etiketlerini günceller (akış/kapasite formatında)
     */
    private void updateEdgeLabels(Graph graph, int[][] graphFinal, 
                                   ArrayList<EdgeInfo> edgeList, int nodeCount) {
        for (int i = 0; i < nodeCount; i++) {
            for (int j = 0; j < nodeCount; j++) {
                if (graphFinal[i][j] != 0) {
                    String newLabel = resultGraph[i][j] + " / " + graphFinal[i][j];
                    System.out.println("Kenar [" + i + "->" + j + "]: " + newLabel);
                    
                    updateEdgeAttribute(graph, edgeList, i, j, newLabel, Constants.COLOR_EDGE_DEFAULT);
                }
            }
        }
    }
    
    /**
     * Doymuş kenarları kırmızı renkle işaretler
     */
    private void markSaturatedEdges(Graph graph, int[][] graphFinal, 
                                     ArrayList<EdgeInfo> edgeList, int nodeCount) {
        for (int i = 0; i < nodeCount; i++) {
            for (int j = 0; j < nodeCount; j++) {
                if (graphFinal[i][j] != 0 && graphFinal[i][j] != resultGraph[i][j]) {
                    updateEdgeAttribute(graph, edgeList, i, j, null, Constants.COLOR_EDGE_SATURATED);
                }
            }
        }
    }
    
    /**
     * Belirli bir kenarın özelliklerini günceller
     */
    private void updateEdgeAttribute(Graph graph, java.util.ArrayList<EdgeInfo> edgeList, 
                                     int from, int to, String label, String color) {
        Iterator<Edge> edgeIterator = graph.edges().iterator();
        while (edgeIterator.hasNext()) {
            Edge edge = edgeIterator.next();
            int id = edge.getIndex();
            
            if (id < edgeList.size()) {
                EdgeInfo edgeInfo = edgeList.get(id);
                int firstNd = Integer.parseInt(edgeInfo.getFirstNd());
                int secondNd = Integer.parseInt(edgeInfo.getSecondNd());
                
                if (firstNd == from && secondNd == to) {
                    if (label != null) {
                        edgeInfo.setCapacity(label);
                        edge.setAttribute("ui.label", label);
                    }
                    edge.setAttribute("ui.style", "fill-color: " + color + ";");
                }
            }
        }
    }
    
    /**
     * Sonuç grafını döndürür
     */
    public static int[][] getResultGraph() {
        return resultGraph;
    }
}
