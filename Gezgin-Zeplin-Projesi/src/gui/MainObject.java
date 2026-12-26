package gui;

import java.io.File;

import javafx.application.Application;
import javafx.beans.value.ObservableValue;
import javafx.collections.FXCollections;
import javafx.collections.ObservableList;
import javafx.geometry.Pos;
import javafx.scene.Group;
import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.ComboBox;
import javafx.scene.control.Label;
import javafx.scene.control.TextField;
import javafx.scene.image.Image;
import javafx.scene.image.ImageView;
import javafx.scene.layout.AnchorPane;
import javafx.scene.layout.GridPane;
import javafx.scene.layout.HBox;
import javafx.scene.layout.VBox;
import javafx.scene.paint.Color;
import javafx.scene.shape.Line;
import javafx.scene.shape.Circle;
import javafx.scene.text.Text;
import javafx.stage.Modality;
import javafx.stage.Stage;
import node.DosyaIslem;
import node.Sehir;
import node.YolHesap;

public class MainObject extends Application {

	private ObservableList<String> options = FXCollections.observableArrayList("Maksimum Kâr", "%50 Kâr");
	private static ObservableList<String> city = FXCollections.observableArrayList();
	final private Image mapImage = new Image(new File("ek/harita.png").toURI().toString());

	public static void main(String[] args) {
		System.out.println("=== Gezgin Zeplin Projesi Başlatılıyor ===");
		System.out.println("1. Şehir verileri yükleniyor...");
		DosyaIslem.sehirler();
		System.out.println("2. Şehir adları yükleniyor...");
		DosyaIslem.sehirAdi(city);
		System.out.println("3. Komşuluk verileri yükleniyor...");
		DosyaIslem.sehirKomsuluk();
		System.out.println("4. Harita koordinatları yükleniyor...");
		DosyaIslem.sehirResim();
		System.out.println("5. Tüm veriler yüklendi, JavaFX başlatılıyor...");

		launch(args);
	}

	@Override
	public void start(Stage stage) throws Exception {
		System.out.println("6. JavaFX arayüzü oluşturuluyor...");
		double zeplinMasraf = 10;// 100km de 1000 se kilometrede 1 masraf olur km/lira
		double biletFiyat = 20;

		// main frame
		HBox mainLayout = new HBox();// left and right frames will go in there
		// left frame
		HBox leftFrame = new HBox();
		ImageView mapView = new ImageView();
		mapView.setImage(mapImage);
		leftFrame.getChildren().add(mapView);
		// right frame
		VBox rightFrame = new VBox();
		ComboBox optionBox = new ComboBox(options);

		// bottom layer has two options
		GridPane bottomFrame = new GridPane();
		optionBox.getSelectionModel().selectedItemProperty().addListener(
				(ObservableValue observable, Object oldValue, Object newValue) -> {
					// First clear right side of the window
					bottomFrame.getChildren().clear();

					bottomFrame.setVgap(10);
					bottomFrame.setHgap(40);
					ComboBox primCity = new ComboBox(city);
					ComboBox destCity = new ComboBox(city);
					Button opt1Button = new Button("Gönder");
					bottomFrame.add(new Text("Kalkış Noktası"), 0, 0);
					bottomFrame.add(primCity, 0, 1);
					bottomFrame.add(new Text("Varış Noktası"), 1, 0);
					bottomFrame.add(destCity, 1, 1);
					String number[] = new String[46];
					for (int i = 5, j = 0; i < 51; i++, j++) {
						number[j] = Integer.toString(i);
					}

					if (newValue.equals(options.get(0))) {
						bottomFrame.add(opt1Button, 0, 3);
						bottomFrame.add(new Text("Sabit Bilet Fiyatı: " + biletFiyat), 0, 4);

						opt1Button.setOnAction(event -> {
							if (primCity.getSelectionModel().getSelectedItem() == null ||
									destCity.getSelectionModel().getSelectedItem() == null) {
								mesajPenceresi("Kalkış ve varış şehirleri seçmeyi unutmayın");
							} else if (primCity.getSelectionModel().getSelectedItem() == destCity.getSelectionModel()
									.getSelectedItem()) {
								mesajPenceresi("Kalkış ve varış noktaları aynı olamaz");
							} else {
								System.out.println("\n=== Maksimum Kâr Hesaplaması ===");
								System.out.println("Kalkış şehri: " + primCity.getSelectionModel().getSelectedItem());
								System.out.println("Varış şehri: " + destCity.getSelectionModel().getSelectedItem());

								bottomFrame.add(new Text("Kâr için yolcu sayısı: "), 0, 5);
								Sehir ist = DosyaIslem
										.plakadanSehirBul(primCity.getSelectionModel().getSelectedIndex() + 1);
								Sehir koc = DosyaIslem
										.plakadanSehirBul(destCity.getSelectionModel().getSelectedIndex() + 1);

								System.out.println("İlk şehrimiz: " + ist.getIsim());
								System.out.println("İkinci şehrimiz: " + koc.getIsim());
								System.out.println("Aralarındaki yatay mesafe: "
										+ String.format("%.2f", ist.mesafeHesap(koc)) + " km");
								System.out.println("Rakım farkı: " + (ist.getRakim() - koc.getRakim()) + " m");
								System.out.println("Rakım hesabı (ara adım): "
										+ String.format("%.2f", ist.rakimHesap(koc, 1)) + " m");
								System.out.println("Maliyeti: " + String.format("%.2f", ist.maliyetHesap(koc, 2)));
								System.out.println("Aradaki min gereken açı: " + String.format("%.2f",
										Math.toDegrees(Math.atan((Math.abs(koc.getRakim() - ist.getRakim()) + 50)
												/ ist.mesafeHesap(koc))))
										+ " derece");

								YolHesap y1 = new YolHesap();
								y1.maksimumKar(
										DosyaIslem
												.plakadanSehirBul(primCity.getSelectionModel().getSelectedIndex() + 1),
										DosyaIslem
												.plakadanSehirBul(destCity.getSelectionModel().getSelectedIndex() + 1),
										zeplinMasraf, biletFiyat);
							}

						});
					} else {
						bottomFrame.add(new Text("Yolcu sayısı:"), 0, 3);
						bottomFrame.add(opt1Button, 0, 4);
						opt1Button.setOnAction(event -> {

							if (primCity.getSelectionModel().getSelectedItem() == null ||
									destCity.getSelectionModel().getSelectedItem() == null) {
								mesajPenceresi("Kalkış ve varış şehirleri seçmeyi unutmayın");
							} else if (primCity.getSelectionModel().getSelectedItem() == destCity.getSelectionModel()
									.getSelectedItem()) {
								mesajPenceresi("Kalkış ve varış noktaları aynı olamaz");
							} else {
								System.out.println("\n=== %50 Kâr Hesaplaması ===");
								System.out.println("Kalkış şehri: " + primCity.getSelectionModel().getSelectedItem());
								System.out.println("Varış şehri: " + destCity.getSelectionModel().getSelectedItem());

								bottomFrame.add(new Text("Kâr için yolcu sayısı: "), 0, 5);

								Sehir ist = DosyaIslem
										.plakadanSehirBul(primCity.getSelectionModel().getSelectedIndex() + 1);
								Sehir koc = DosyaIslem
										.plakadanSehirBul(destCity.getSelectionModel().getSelectedIndex() + 1);

								YolHesap y1 = new YolHesap();
								y1.elliKar(ist, koc, zeplinMasraf);
							}
						});
					}
				});

		rightFrame.getChildren().addAll(optionBox, bottomFrame);
		mainLayout.getChildren().addAll(leftFrame, rightFrame);

		// Scene
		Scene scene = new Scene(mainLayout, 800, 300);
		stage.setScene(scene);
		stage.setTitle("Gezgin Zeplin - Rota Hesaplama");
		stage.setResizable(false);
		System.out.println("7. JavaFX arayüzü hazır, pencere gösteriliyor...");
		stage.show();
		System.out.println("8. Uygulama başarıyla başlatıldı!");
	}

	public void mesajPenceresi(String msg) {
		Stage window = new Stage();
		VBox layout = new VBox();
		Label text = new Label(msg);

		layout.getChildren().add(text);
		layout.setAlignment(Pos.CENTER);
		Scene scene = new Scene(layout, 300, 50);
		window.initModality(Modality.APPLICATION_MODAL);
		window.setScene(scene);
		window.setTitle("Hata");
		window.show();
	}

	public void cizimPenceresi(int[] yol) {
		Stage window = new Stage();
		Group layout = new Group();
		AnchorPane anchor = new AnchorPane();
		Image image = new Image(new File("ek/harita-buyuk.png").toURI().toString());
		ImageView mapView = new ImageView();
		mapView.setImage(image);
		anchor.getChildren().add(mapView);
		int window_w = 1000;
		int window_h = 450;

		Line line = new Line(0, 0, 0, 0);
		line.setStrokeWidth(2);
		line.setFill(null);
		line.setStroke(Color.BLACK);
		Circle circle = new Circle(0, 0, 0);
		circle.setStroke(Color.BLACK);
		// circle.setFill(null);
		circle.setStrokeWidth(2);
		int genislik = 9;
		for (int i = 0; i < yol.length - 1; i++) {
			Sehir s = DosyaIslem.plakadanSehirBul(yol[i]);
			Sehir ite = DosyaIslem.plakadanSehirBul(yol[i + 1]);

			circle = new Circle(s.image_x, s.image_y, genislik);
			line = new Line(s.image_x, s.image_y, ite.image_x, ite.image_y);
			anchor.getChildren().addAll(circle, line);
		}
		Sehir s = DosyaIslem.plakadanSehirBul(yol[yol.length - 1]);
		circle = new Circle(s.image_x, s.image_y, genislik);

		Scene scene = new Scene(anchor, window_w, window_h);
		window.setScene(scene);
		window.setTitle("Gidilen Yol");
		window.show();
	}
}