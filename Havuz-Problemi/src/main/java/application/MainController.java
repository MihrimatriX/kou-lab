package application;

import javafx.event.ActionEvent;
import javafx.fxml.FXML;
import javafx.scene.control.Label;
import javafx.scene.control.TextField;

import org.graphstream.graph.Graph;
import org.graphstream.graph.Node;
import org.graphstream.graph.implementations.SingleGraph;

/**
 * Ana sayfa kontrolcüsü - Musluk sayısını alır ve graf oluşturur
 */
public class MainController {
	
	private static int muslukSayisi = 0;
	
	@FXML
	private Label lblStatus;
	
	@FXML
	private TextField txtMuslukSayisi;
	
	/**
	 * Musluk sayısını alır ve graf oluşturur
	 */
	@FXML
	public void handleTakeMuslukSayisi(ActionEvent event) {
		String input = txtMuslukSayisi.getText().trim();
		
		if (input.isEmpty()) {
			lblStatus.setText(Constants.MSG_ENTER_MUSLUK_COUNT);
			return;
		}
		
		try {
			int muslukCount = Integer.parseInt(input);
			
			if (muslukCount <= 0 || muslukCount > Constants.MAX_NODES) {
				lblStatus.setText("Musluk sayısı 1-" + Constants.MAX_NODES + " arasında olmalıdır!");
				return;
			}
			
			muslukSayisi = muslukCount;
			System.out.println("Musluk Sayisi: " + muslukSayisi);
			lblStatus.setText(Constants.MSG_GENERATING_GRAPH);
			
			// Graf oluştur ve göster
			Graph graph = createGraph(muslukSayisi);
			GraphWindow.show(graph);
			
			// Bir sonraki sayfaya geç
			Main.setPane(1);
			
		} catch (NumberFormatException e) {
			lblStatus.setText("Lütfen geçerli bir sayı giriniz!");
		} catch (Exception e) {
			lblStatus.setText("Hata oluştu: " + e.getMessage());
			System.err.println("Graf oluşturulurken hata: " + e.getMessage());
		}
	}
	
	/**
	 * Düğümleri içeren basit bir graf oluşturur
	 */
	private Graph createGraph(int nodeCount) {
		Graph graph = new SingleGraph("Node Görünümü");
		graph.setStrict(false);
		graph.setAutoCreate(true);
		
		for (int i = 0; i < nodeCount; i++) {
			graph.addNode(String.valueOf(i));
		}
		
		// Düğümlere label ekle
		for (Node node : graph) {
			node.setAttribute("ui.label", node.getId());
		}
		
		return graph;
	}
	
	/**
	 * Musluk sayısını döndürür
	 */
	public static int getMuslukSayisi() {
		return muslukSayisi;
	}
}
