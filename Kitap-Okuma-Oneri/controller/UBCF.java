package controller;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import java.util.Map.Entry;
import java.util.Set;

import model.BookModel;
import model.BookRateModel;

public class UBCF {
	
	private static int user_id;
	public static volatile HashMap<Integer, ArrayList<BookRateModel>> users = new HashMap<Integer, ArrayList<BookRateModel>>();
	public static HashMap<String, Integer> bookList = new HashMap<String, Integer>();
	
	public static Set<Entry<Integer, ArrayList<BookRateModel>>> set;
	public static Iterator<Entry<Integer, ArrayList<BookRateModel>>> iterate;
	
	public static int getUser_id() {
		return user_id;
	}
	
	public static void setUser_id(int id) {
		user_id = id;
	}
	
	
	
	public static void getMapData() {
		HashMap<Integer, ArrayList<BookRateModel>> loaded = new HashMap<Integer, ArrayList<BookRateModel>>();
		Database.getMapData(loaded, bookList);
		users = loaded;
	}
	
	// Verilen oyu bellekteki listeye de isle; oneriler program yeniden acilmadan guncel olsun
	public static void setRating(int userId, String isbn, int rate) {
		ArrayList<BookRateModel> list = users.computeIfAbsent(userId, k -> new ArrayList<BookRateModel>());
		for(BookRateModel m : list) {
			if(m.getIsbn().equals(isbn)) {
				m.setRate(rate);
				return;
			}
		}
		list.add(new BookRateModel(isbn, rate));
	}
	
	public static double calculate(int id) {
		//user_id -> id karsilastir
		/// up	  / down
		/// d1.d2 / ||d1|| * ||d2||
		// carpimlar buyuk listelerde int sinirini astigi icin double
		double up = 0, down = 0;
		ArrayList<BookRateModel> list1 = users.get(user_id);
		ArrayList<BookRateModel> list2 = users.get(id);
		
		// Null kontrolü
		if(list1 == null || list2 == null || list1.isEmpty() || list2.isEmpty()) {
			return 0;
		}

		//up
		for(int i=0; i<list1.size(); i++) {
			for(int j=0; j<list2.size(); j++) {
				if(list1.get(i).getIsbn().equals(list2.get(j).getIsbn())) {
					up += list1.get(i).getRate() * list2.get(j).getRate();
					break;
				}
			}
		}
		if( up == 0) return 0;
		
		//down
		for(int i = 0; i<list1.size(); i++) down += Math.pow(list1.get(i).getRate(), 2);
		double temp = 0;
		for(int i = 0; i<list2.size(); i++) temp += Math.pow(list2.get(i).getRate(), 2);
		down = Math.sqrt(down) * Math.sqrt(temp);
		
		//System.out.println("Up: " + up + " Down: " + down );
		//System.out.println("Up/down: " + up / (double) down);
		
		if(down == 0) return 0;
		return up/ down;
	}

	public static BookModel[] rating() {
		System.out.println("start");
		System.out.println("User id: " + user_id);
		
		set = users.entrySet();
		iterate = set.iterator();
		
		int enYakin = 1;
		double yakinlik = 0;
		
		while(iterate.hasNext()) {
			Map.Entry<Integer, ArrayList<BookRateModel>> me = (Map.Entry<Integer, ArrayList<BookRateModel>>)iterate.next();
			//10 kitap oylamamis kisilerle karsilastirma ve kendinle karsilastirma
			//System.out.println(users.get(me.getKey()));
			ArrayList<BookRateModel> userRatings = users.get(me.getKey());
			if(userRatings == null || userRatings.size() < 10 || user_id == me.getKey())
				continue;
			
			//arttikca yakinlik artar
			double similarity = calculate(me.getKey());
			if(similarity > yakinlik ) {
				yakinlik = similarity;
				enYakin = me.getKey();
			}
			
		}
		
		//kullaniciya gore kitap dondur
		/*System.out.println("kitaplar");
		for(int i=0; i<users.get(enYakin).size(); i++) {
			System.out.println(users.get(enYakin).get(i).getIsbn());
		}*/
		
		BookModel[] books = new BookModel[3];
		ArrayList<BookRateModel> enYakinUserBooks = users.get(enYakin);
		
		if(enYakinUserBooks == null || enYakinUserBooks.isEmpty()) {
			return books; // Boş array döndür
		}
		
		String[] isbn = new String[Math.min(15, enYakinUserBooks.size())];
		for(int i=0; i<isbn.length; i++) {
			isbn[i] = enYakinUserBooks.get(i).getIsbn();
		}
		
		int count =0;
		for(int j =0; j<isbn.length && count<books.length; j++) {
			BookModel book = Database.getBooks(isbn[j]);
			if(book != null) {
				books[count] = book;
				count++;
			}
		}
		return books;
	}
	
}
