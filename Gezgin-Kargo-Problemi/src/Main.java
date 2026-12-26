import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import javax.swing.JOptionPane;

public class Main {
	public static void main(String[] args) throws IOException {
		// Dosya yollarını proje kök dizinine göre ayarla
		String projectRoot = new File(System.getProperty("user.dir")).getAbsolutePath();
		File projectRootFile = new File(projectRoot);

		// Eğer src dizinindeysek bir üst dizine çık
		if (projectRootFile.getName().equals("src") ||
				projectRootFile.getName().equals("target")) {
			projectRoot = projectRootFile.getParent();
		}

		File costF = new File(projectRoot, "res_mesafeler.txt");
		File cityF = new File(projectRoot, "res_sehirler.txt");

		if (!costF.exists() || !cityF.exists()) {
			if (!costF.exists())
				System.err.println(
						"HATA: res_mesafeler.txt dosyasi bulunamadi. Aranan konum: " + costF.getAbsolutePath());
			if (!cityF.exists())
				System.err
						.println("HATA: res_sehirler.txt dosyasi bulunamadi. Aranan konum: " + cityF.getAbsolutePath());
			JOptionPane.showMessageDialog(null,
					"res_mesafeler.txt veya res_sehirler.txt bulunamadı.\nAranan klasör: " + projectRoot, "Hata",
					JOptionPane.ERROR_MESSAGE);
			return;
		}

		BufferedReader costsReader = new BufferedReader(new FileReader(costF, StandardCharsets.UTF_8));
		String line = costsReader.readLine();

		HashMap<HashSet<Integer>, Integer> costs = new HashMap<>();
		for (int lineNum = 0; line != null; lineNum++) {
			String[] sCosts = line.split(" ");

			for (int i = 0; i < sCosts.length; i++) {
				if (i == lineNum)
					continue;

				int cost = Integer.parseInt(sCosts[i]);
				HashSet<Integer> set = new HashSet<>();
				set.add(lineNum + 1);
				set.add(i + 1);

				costs.put(set, cost);
			}

			line = costsReader.readLine();
		}

		City.loadCosts(costs);
		costsReader.close();

		ArrayList<City> citiesArrayList = new ArrayList<>();

		BufferedReader citiesReader = new BufferedReader(new FileReader(cityF, StandardCharsets.UTF_8));
		line = citiesReader.readLine();
		while (line != null) {
			String[] pairs = line.split(" ");
			City toAdd = new City();

			for (String pair : pairs) {
				String[] kv = pair.split("=");
				String key = kv[0];
				String value = kv[1];

				switch (key) {
					case "plaka": {
						toAdd.setPlateNum(Integer.parseInt(value));
						break;
					}
					case "ad": {
						toAdd.setName(value);
						break;
					}
					case "enlem": {
						toAdd.setLat(Float.parseFloat(value));
						break;
					}
					case "boylam": {
						toAdd.setLng(Float.parseFloat(value));
						break;
					}
					case "komsular": {
						String[] adjacentsStr = value.split(",");
						int[] adjacentsInt = new int[adjacentsStr.length];

						for (int i = 0; i < adjacentsStr.length; i++)
							adjacentsInt[i] = Integer.parseInt(adjacentsStr[i]);

						toAdd.setConnected(adjacentsInt);
						break;
					}
				}
			}

			citiesArrayList.add(toAdd);
			line = citiesReader.readLine();
		}
		citiesReader.close();

		City[] cities = citiesArrayList.toArray(new City[0]);

		if (cities.length == 0) {
			System.err.println("HATA: Hiç şehir yüklenemedi!");
			return;
		}

		System.out.println(cities.length + " şehir başarıyla yüklendi.");
		new MapDrawer(cities);
	}
}