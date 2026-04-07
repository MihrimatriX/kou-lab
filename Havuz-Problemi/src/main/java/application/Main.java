package application;

import javafx.application.Application;
import javafx.fxml.FXMLLoader;
import javafx.stage.Stage;
import javafx.scene.Scene;
import javafx.scene.layout.AnchorPane;
import javafx.scene.layout.GridPane;

import java.util.ArrayList;
import java.util.List;

/**
 * Havuz Problemi - Max-Flow/Min-Cut Uygulaması
 * JavaFX ile maksimum akış ve minimum kesit hesaplayan uygulama
 */
public class Main extends Application {
	
	private static AnchorPane root;
	private static int currentPaneIndex = 0;
	private static List<GridPane> panes = new ArrayList<>();
	
	public static void main(String[] args) {
		launch(args);
	}
	
	@Override
	public void start(Stage primaryStage) {
		try {
			// FXML dosyalarını yükle
			root = FXMLLoader.load(getClass().getResource("/application/anchor.fxml"));
			
			panes.add(FXMLLoader.load(getClass().getResource("/application/Main.fxml")));
			panes.add(FXMLLoader.load(getClass().getResource("/application/First.fxml")));
			
			root.getChildren().add(panes.get(0));
			
			Scene scene = new Scene(root, Constants.WINDOW_WIDTH, Constants.WINDOW_HEIGHT);
			scene.getStylesheets().add(getClass().getResource("/application/application.css").toExternalForm());
			
			primaryStage.setTitle("Havuz Problemi");
			primaryStage.setScene(scene);
			primaryStage.show();
			
		} catch (Exception e) {
			System.err.println("Uygulama başlatılırken hata oluştu: " + e.getMessage());
			e.printStackTrace();
		}
	}

	/**
	 * Aktif pane'i değiştirir
	 * @param index Yeni pane indeksi
	 */
	public static void setPane(int index) {
		if (index < 0 || index >= panes.size()) {
			System.err.println("Geçersiz pane indeksi: " + index);
			return;
		}
		
		root.getChildren().remove(panes.get(currentPaneIndex));
		root.getChildren().add(panes.get(index));
		currentPaneIndex = index;
	}
	
	/**
	 * Belirtilen indeksteki pane'i döndürür
	 * @param index Pane indeksi
	 * @return GridPane nesnesi
	 */
	public static GridPane getPane(int index) {
		if (index < 0 || index >= panes.size()) {
			return null;
		}
		return panes.get(index);
	}
}
