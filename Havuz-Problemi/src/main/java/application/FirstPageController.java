package application;

import javafx.collections.FXCollections;
import javafx.collections.ObservableList;
import javafx.event.ActionEvent;
import javafx.fxml.FXML;
import javafx.fxml.Initializable;
import javafx.scene.control.Label;
import javafx.scene.control.TableColumn;
import javafx.scene.control.TableView;
import javafx.scene.control.TextField;
import javafx.scene.control.cell.PropertyValueFactory;

import java.net.URL;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.ResourceBundle;

import org.graphstream.graph.Edge;
import org.graphstream.graph.Graph;
import org.graphstream.graph.Node;
import org.graphstream.graph.implementations.SingleGraph;

/**
 * Graf oluşturma ve Max-Flow/Min-Cut hesaplama kontrolcüsü
 */
public class FirstPageController implements Initializable {
	
	private static int startNode;
	private static int finishNode;
	private static ArrayList<EdgeInfo> edgeList = new ArrayList<>();
	private static int[][] graphMatrix = new int[Constants.MAX_GRAPH_SIZE][Constants.MAX_GRAPH_SIZE];
	private static int[][] graphFinal = new int[Constants.MAX_GRAPH_SIZE][Constants.MAX_GRAPH_SIZE];
	private static Graph graph = new SingleGraph("Graf Görünümü");
	
	private final MaxFlow maxFlow = new MaxFlow();
	private final MinCut minCut = new MinCut();
	private final ObservableList<EdgeInfo> edgeData = FXCollections.observableArrayList();
	
	@FXML
	private Label lblStatus;
	
	@FXML
	private TextField finishNodeField;
	
	@FXML
	private TextField startNodeField;
	
	@FXML
	private TextField firstNodeField;
	
	@FXML
	private TextField secondNodeField;
	
	@FXML
	private TextField txtCapacity;
	
	@FXML
	private TableView<EdgeInfo> edgeInfoTable;
	
	/**
	 * Başlangıç ve bitiş düğümlerini kaydeder ve graf oluşturur
	 */
	@FXML
	public void handleSaveNodeInfos(ActionEvent event) {
		try {
			startNode = Integer.parseInt(startNodeField.getText().trim());
			finishNode = Integer.parseInt(finishNodeField.getText().trim());
			
			int muslukSayisi = MainController.getMuslukSayisi();
			if (startNode < 0 || startNode >= muslukSayisi || 
				finishNode < 0 || finishNode >= muslukSayisi) {
				lblStatus.setText("Düğüm numaraları 0-" + (muslukSayisi - 1) + " arasında olmalıdır!");
				return;
			}
			
			if (startNode == finishNode) {
				lblStatus.setText("Başlangıç ve bitiş düğümleri farklı olmalıdır!");
				return;
			}
			
			System.out.println("Baslangic Dugumu: " + startNode);
			System.out.println("Bitis Dugumu: " + finishNode);
			
			initializeGraph();
			GraphWindow.show(graph);
			
		} catch (NumberFormatException e) {
			lblStatus.setText("Lütfen geçerli sayılar giriniz!");
		} catch (Exception e) {
			lblStatus.setText("Hata: " + e.getMessage());
			System.err.println("Düğüm bilgileri kaydedilirken hata: " + e.getMessage());
		}
	}
	
	/**
	 * Yeni bir kenar ekler
	 */
	@FXML
	public void handleSetGraph(ActionEvent event) {
		try {
			int firstNd = Integer.parseInt(firstNodeField.getText().trim());
			int secondNd = Integer.parseInt(secondNodeField.getText().trim());
			int capacity = Integer.parseInt(txtCapacity.getText().trim());
			
			int muslukSayisi = MainController.getMuslukSayisi();
			if (firstNd < 0 || firstNd >= muslukSayisi || 
				secondNd < 0 || secondNd >= muslukSayisi) {
				lblStatus.setText("Düğüm numaraları geçersiz!");
				return;
			}
			
			if (capacity <= 0) {
				lblStatus.setText("Kapasite pozitif bir sayı olmalıdır!");
				return;
			}
			
			EdgeInfo edgeInfo = new EdgeInfo(
				String.valueOf(firstNd),
				String.valueOf(secondNd),
				String.valueOf(capacity)
			);
			
			edgeData.add(edgeInfo);
			edgeList.add(edgeInfo);
			graphMatrix[firstNd][secondNd] = capacity;
			
			firstNodeField.clear();
			secondNodeField.clear();
			txtCapacity.clear();
			
		} catch (NumberFormatException e) {
			lblStatus.setText("Lütfen geçerli sayılar giriniz!");
		}
	}
	
	/**
	 * Graf matrisini oluşturur ve yazdırır
	 */
	private void buildGraphMatrix() {
		int nodeCount = graph.getNodeCount();
		System.out.println("Olusturulan Grafin Matrisi:\n");
		
		for (int i = 0; i < nodeCount; i++) {
			for (int j = 0; j < nodeCount; j++) {
				graphFinal[i][j] = graphMatrix[i][j];
				System.out.print(graphMatrix[i][j] + "  ");
			}
			System.out.println();
		}
	}
	
	/**
	 * Grafi görselleştirir
	 */
	@FXML
	public void handleShowGraph(ActionEvent event) {
		buildGraphMatrix();
		initializeGraph();
		
		// Kenarları ekle
		for (int i = 0; i < edgeList.size(); i++) {
			String edgeId = edgeList.get(i).getFirstNd() + "_" + edgeList.get(i).getSecondNd();
			try {
				graph.addEdge(edgeId, edgeList.get(i).getFirstNd(), edgeList.get(i).getSecondNd(), true);
			} catch (Exception e) {
				// Kenar zaten varsa devam et
				System.out.println("Kenar zaten mevcut: " + edgeId);
			}
		}
		
		// Düğümleri stillendir
		styleNodes();
		
		// Kenarları stillendir
		styleEdges();
	}
	
	/**
	 * Grafi başlangıç durumuna getirir
	 */
	private void initializeGraph() {
		graph.setStrict(false);
		graph.setAutoCreate(true);
		
		int muslukSayisi = MainController.getMuslukSayisi();
		for (int i = 0; i < muslukSayisi; i++) {
			try {
				graph.addNode(String.valueOf(i));
			} catch (Exception e) {
				// Düğüm zaten varsa devam et
			}
		}
	}
	
	/**
	 * Düğümleri stillendirir
	 */
	private void styleNodes() {
		for (Node node : graph) {
			node.setAttribute("ui.label", node.getId());
			if (node.getId().equals(String.valueOf(startNode)) || 
				node.getId().equals(String.valueOf(finishNode))) {
				node.setAttribute("ui.style", "fill-color: " + Constants.COLOR_SOURCE_SINK + ";");
			}
		}
	}
	
	/**
	 * Kenarları stillendirir
	 */
	private void styleEdges() {
		Iterator<Edge> edgeIterator = graph.edges().iterator();
		while (edgeIterator.hasNext()) {
			Edge edge = edgeIterator.next();
			int id = edge.getIndex();
			if (id < edgeList.size()) {
				edge.setAttribute("ui.style", "fill-color: " + Constants.COLOR_EDGE_DEFAULT + ";");
				edge.setAttribute("ui.label", edgeList.get(id).getCapacity());
			}
		}
	}
	
	/**
	 * Minimum kesit hesaplar
	 */
	@FXML
	public void handleMinCut(ActionEvent event) {
		if (!validateNodes()) {
			return;
		}
		
		System.out.println("\nMin Cut");
		String edges = minCut.minCutMethod(graphMatrix, startNode, finishNode);
		lblStatus.setText("Minimum kesit kenarları: " + (edges.isEmpty() ? "yok" : edges));
	}
	
	/**
	 * Maksimum akış hesaplar
	 */
	@FXML
	public void handleMaxFlow(ActionEvent event) {
		if (!validateNodes()) {
			return;
		}
		
		int result = maxFlow.fordFulkerson(graphMatrix, startNode, finishNode, graph.getNodeCount());
		System.out.println("Max Flow: " + result);
		lblStatus.setText("Maksimum akış: " + result);
	}
	
	/**
	 * Düğüm bilgilerinin geçerli olup olmadığını kontrol eder
	 */
	private boolean validateNodes() {
		if (edgeList.isEmpty()) {
			lblStatus.setText("Lütfen önce kenarları ekleyiniz!");
			return false;
		}
		// Düğümler kaydedilmeden başlangıç = bitiş = 0 kalır ve akış döngüsü bitmez
		if (startNode == finishNode) {
			lblStatus.setText("Lütfen önce başlangıç ve bitiş düğümlerini kaydediniz!");
			return false;
		}
		return true;
	}
	
	/**
	 * Tablo sütunlarını başlatır
	 */
	@Override
	public void initialize(URL url, ResourceBundle rb) {
		TableColumn<EdgeInfo, String> firstColumn = new TableColumn<>("Birinci Dugum");
		TableColumn<EdgeInfo, String> secondColumn = new TableColumn<>("Ikinci Dugum");
		TableColumn<EdgeInfo, String> thirdColumn = new TableColumn<>("Kapasite");
		
		firstColumn.setCellValueFactory(new PropertyValueFactory<>("firstNd"));
		secondColumn.setCellValueFactory(new PropertyValueFactory<>("secondNd"));
		thirdColumn.setCellValueFactory(new PropertyValueFactory<>("capacity"));
		
		edgeInfoTable.getColumns().addAll(firstColumn, secondColumn, thirdColumn);
		edgeInfoTable.setItems(edgeData);
	}
	
	/**
	 * Grafi döndürür (diğer sınıflar için getter)
	 */
	public static Graph getGraph() {
		return graph;
	}
	
	/**
	 * Kenar listesini döndürür
	 */
	public static ArrayList<EdgeInfo> getEdgeList() {
		return edgeList;
	}
	
	/**
	 * Final graf matrisini döndürür
	 */
	public static int[][] getGraphFinal() {
		return graphFinal;
	}
}
