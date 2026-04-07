package application;

import javafx.beans.property.SimpleStringProperty;
import javafx.beans.property.StringProperty;

/**
 * Kenar bilgilerini tutan model sınıfı (Table View için)
 */
public class EdgeInfo {
	
	private final StringProperty firstNd;
	private final StringProperty secondNd;
	private final StringProperty capacity;
	
	public EdgeInfo(String firstNd, String secondNd, String capacity) {
		this.firstNd = new SimpleStringProperty(firstNd);
		this.secondNd = new SimpleStringProperty(secondNd);
		this.capacity = new SimpleStringProperty(capacity);
	}
	
	public String getFirstNd() {
		return firstNd.get();
	}
	
	public void setFirstNd(String value) {
		firstNd.set(value);
	}
	
	public StringProperty firstNdProperty() {
		return firstNd;
	}
	
	public String getSecondNd() {
		return secondNd.get();
	}
	
	public void setSecondNd(String value) {
		secondNd.set(value);
	}
	
	public StringProperty secondNdProperty() {
		return secondNd;
	}
	
	public String getCapacity() {
		return capacity.get();
	}
	
	public void setCapacity(String value) {
		capacity.set(value);
	}
	
	public StringProperty capacityProperty() {
		return capacity;
	}
}
