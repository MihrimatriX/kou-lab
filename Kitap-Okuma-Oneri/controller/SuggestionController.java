package controller;

import javafx.application.Platform;
import javafx.fxml.FXML;
import javafx.scene.control.Label;
import javafx.scene.image.Image;
import javafx.scene.image.ImageView;
import model.BookModel;

public class SuggestionController {

	@FXML private ImageView imgview1;
	@FXML private ImageView imgview2;
	@FXML private ImageView imgview3;
	@FXML private Label text1;
	@FXML private Label text2;
	@FXML private Label text3;
	
	public static BookModel[] books = new BookModel[3]; 
	
	public void initialize() {
		show(books[0], text1, imgview1);
		show(books[1], text2, imgview2);
		show(books[2], text3, imgview3);
	}
	
	private void show(BookModel book, Label text, ImageView view) {
		if (book == null) {
			text.setText("Öneri yok");
			return;
		}
		text.setText(book.getName());
		
		new Thread(new Runnable() {
			public void run() {
				Image img = MainWindowController.loadCover(book.getImageLink());
				Platform.runLater(() -> view.setImage(img));
			}
		}).start();
	}
	
}
