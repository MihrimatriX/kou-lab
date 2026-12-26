package application;

import java.util.HashMap;
import java.util.Map;

import javafx.scene.Parent;
import javafx.scene.Scene;
import javafx.stage.Stage;

import org.graphstream.graph.Graph;
import org.graphstream.ui.fx_viewer.FxViewer;
import org.graphstream.ui.javafx.FxGraphRenderer;
import org.graphstream.ui.view.Viewer;

/**
 * Grafı ayrı bir pencerede gösterir.
 * GraphStream 2'de graph.display() yeni bir JavaFX uygulaması başlatmaya çalıştığı için
 * görüntüleyici burada, çalışan uygulamanın içinde açılır.
 */
public final class GraphWindow {
	
	private static final int WIDTH = 800;
	private static final int HEIGHT = 600;
	
	// Aynı graf için ikinci pencere açılmasın
	private static final Map<Graph, Stage> openWindows = new HashMap<>();
	
	private GraphWindow() {
		// Utility sınıfı - örnek oluşturulamaz
	}
	
	/**
	 * Graf penceresini açar; zaten açıksa öne getirir
	 */
	public static void show(Graph graph) {
		Stage open = openWindows.get(graph);
		if (open != null) {
			open.toFront();
			return;
		}
		
		FxViewer viewer = new FxViewer(graph, Viewer.ThreadingModel.GRAPH_IN_GUI_THREAD);
		viewer.enableAutoLayout();
		Parent view = (Parent) viewer.addDefaultView(false, new FxGraphRenderer());
		
		Stage stage = new Stage();
		stage.setTitle(graph.getId());
		stage.setScene(new Scene(view, WIDTH, HEIGHT));
		stage.setOnHidden(e -> {
			openWindows.remove(graph);
			viewer.close(); // yerleşim iş parçacığı da kapanır
		});
		openWindows.put(graph, stage);
		stage.show();
	}
}
