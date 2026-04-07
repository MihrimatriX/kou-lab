import java.util.*;

/**
 * A* algoritması kullanarak iki şehir/bir çok şehir arasındaki en kısa mesafeyi
 * bulan sınıf.
 */
public class PathFinder {
	private final City[] cities;

	/**
	 * PathFinder sınıfı yapıcı metodu.
	 *
	 * @param cities tüm şehirler
	 */
	public PathFinder(City[] cities) {
		this.cities = cities;
	}

	/**
	 * İki şehir arasındaki en kısa yolu A* algoritması kullanarak bulan metot.
	 *
	 * @param from başlangıç şehri
	 * @param to   varış şehri
	 * @return en kısa yol
	 */
	public Path findPath(City from, City to) {
		if (from == null || to == null || from.equals(to)) {
			Path path = new Path();
			path.cities.add(from);
			path.cost = 0;
			return path;
		}

		Queue<PathCity> openSet = new PriorityQueue<>();
		Map<City, PathCity> allNodes = new HashMap<>();
		Set<City> closedSet = new HashSet<>(); // Ziyaret edilen şehirleri takip et

		Integer initialHeuristic = City.getCost(from, to);
		float initialEstimate = initialHeuristic != null ? initialHeuristic : Float.MAX_VALUE;
		PathCity start = new PathCity(from, null, 0.f, initialEstimate);
		openSet.add(start);
		allNodes.put(from, start);

		while (!openSet.isEmpty()) {
			PathCity next = openSet.poll();

			// Eğer bu düğüm zaten kapalıysa atla
			if (closedSet.contains(next.getCurrent()))
				continue;

			if (next.getCurrent().equals(to)) {
				Path path = new Path();
				PathCity current = next;
				path.cost = current.getPathScore();
				do {
					path.cities.add(0, current.getCurrent());
					current = allNodes.get(current.getPrevious());
				} while (current != null);
				return path;
			}

			closedSet.add(next.getCurrent());

			for (int plateNum : next.getCurrent().getConnected()) {
				// Dizi sınırlarını kontrol et
				if (plateNum < 1 || plateNum > cities.length)
					continue;

				City connection = cities[plateNum - 1];

				// Zaten kapalı setteyse atla
				if (closedSet.contains(connection))
					continue;

				PathCity nextNode = allNodes.getOrDefault(connection, new PathCity(connection));
				allNodes.put(connection, nextNode);

				Integer cost = City.getCost(next.getCurrent(), connection);
				if (cost == null) // Eğer bağlantı yoksa atla
					continue;

				float newScore = next.getPathScore() + cost;
				if (newScore < nextNode.getPathScore()) {
					nextNode.setPrevious(next.getCurrent());
					nextNode.setPathScore(newScore);
					Integer heuristic = City.getCost(connection, to);
					nextNode.setEstimatedScore(newScore + (heuristic != null ? heuristic : Float.MAX_VALUE));
					openSet.add(nextNode);
				}
			}
		}

		return null; // Yol bulunamadı
	}

	/**
	 * Gidilecek şehir dizisi arasındaki rotayı bulan metot.
	 * Gidilecek şehirler arasında A* algoritmasını çağırmaya dayanıyor.
	 * Bu metot gidilecek şehirler arasındaki en kısa rota hangisi olduğunu
	 * umursamadan verilen sıraya göre gider.
	 *
	 * @param destinations gidilecek şehir dizisi
	 * @return bulunan rota
	 */
	public Path findMultiPath(ArrayList<City> destinations) {
		if (destinations == null || destinations.size() < 2) {
			Path path = new Path();
			if (destinations != null && !destinations.isEmpty())
				path.cities.addAll(destinations);
			return path;
		}

		Path totalPath = new Path();
		for (int i = 0; i < destinations.size() - 1; i++) {
			Path path = this.findPath(destinations.get(i), destinations.get(i + 1));

			if (path == null) {
				// Yol bulunamadıysa devam et
				continue;
			}

			// tüm parça rotaları birleştiriyoruz
			if (i > 0 && !path.cities.isEmpty())
				path.cities = new ArrayList<>(path.cities.subList(1, path.cities.size()));

			totalPath.cities.addAll(path.cities);
			totalPath.cost += path.cost;
		}

		return totalPath;
	}

	/**
	 * Gidilecek şehirler arasındaki en kısa, optimize edilmiş rotayı bulan metot.
	 * Optimize etme işlemini PathOptimizer sınıfı genetik optimizasyon algoritması
	 * kullanarak yapıyor.
	 * <p>
	 * Bu metot rotayı optimize etmeden önce greedy en yakın komşu algoritması
	 * kullanarak optimize edilecek
	 * yol için bir kolaylaştırma yapar. Bu greedy algoritma genelde en kısa yolu
	 * vermez ama en kısa yola
	 * yakın yollar verir. Böylece genetik algoritmanın işi bir nevi
	 * kolaylaştırılmış olur.
	 * <p>
	 * Bu metodun rotayı optimize etmek için oluşturduğu PathOptimizer sınıfı başka
	 * bir threadda çalışmalı.
	 * Çünkü optimizasyon işlemi sürekli ve maliyetli olacağı için UI threadını
	 * bloke eder ve kullanıcıya
	 * geri dönüş yapılamaz, kullanıcı uygulamayı kontrol edemez.
	 *
	 * @param destinations gidilecek şehirler
	 * @param listener     başka threadda çalışan PathOptimizer sınıfından gelecek
	 *                     cevapları dinleyecek nesne
	 * @return oluşturulan PathOptimizer sınıfı
	 */
	public PathOptimizer findOptimizedPath(ArrayList<City> destinations, PathOptimizerListener listener) {
		destinations.add(0, cities[40]);
		ArrayList<City> visited = new ArrayList<>();
		City current = destinations.get(0);

		while (destinations.size() > 0) {
			destinations.remove(current);

			float closestCost = Float.POSITIVE_INFINITY;
			City closest = null;
			for (City x : destinations) {
				Path path = this.findPath(current, x);
				if (path.cost < closestCost) {
					closestCost = path.cost;
					closest = x;
				}
			}
			visited.add(current);
			current = closest;
		}

		visited.add(cities[40]);

		listener.onPathFound(this.findMultiPath(visited));

		PathOptimizer pathOptimizer = new PathOptimizer(cities, visited, listener);
		Thread thread = new Thread(pathOptimizer);
		thread.start();

		return pathOptimizer;
	}
}
