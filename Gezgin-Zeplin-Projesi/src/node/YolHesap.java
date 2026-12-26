package node;

import java.util.ArrayList;

public class YolHesap {
	// gidilen sehirler
	public double maliyetD[] = new double[81];
	public static int cizimYolu[];

	/*
	 * gidimeyeceği yolları false yapmak için ikinci bir komsuluk matrisi
	 * olusturuyoruz
	 * public boolean komsuluk[][] = DosyaIslem.komsuluk;
	 */

	public double minMaliyet(Sehir kalkis, Sehir varis, int yolcu) {
		// 999999 = sonsuzluk
		for (int i = 0; i < 81; i++)
			maliyetD[i] = 999999;
		maliyetD[kalkis.getPlaka() - 1] = 0;

		// çıkan yolları bul
		ArrayList<Sehir> sira = new ArrayList<Sehir>();
		sira.clear();
		int siraIndex = 0;
		System.out.println("Kalkış şehri: " + kalkis.getIsim());

		for (int i = 0; i < DosyaIslem.komsuluk[kalkis.getPlaka() - 1].length; i++) {
			Sehir araSehir = DosyaIslem.plakadanSehirBul(DosyaIslem.komsuluk[kalkis.getPlaka() - 1][i]);
			double maliyet = kalkis.maliyetHesap(araSehir, 0);
			if (kalkis.aciHesap(araSehir, 0) <= 80 - yolcu
					&& maliyet + maliyetD[kalkis.getPlaka() - 1] < maliyetD[araSehir.getPlaka() - 1]) {
				// geldiği yol
				araSehir.gidilenYol = new int[1];
				araSehir.gidilenYol[0] = kalkis.getPlaka();

				maliyetD[araSehir.getPlaka() - 1] = maliyet;
				// kalkis ile varis komsu sehir olma durumu
				if (araSehir == varis) {
					// komşu şehirde de çizim yolu dolu olmalı, yoksa sonuç dosyaya yazılamaz
					cizimYolu = new int[] { kalkis.getPlaka(), varis.getPlaka() };
					System.out.println("Son Maliyet: " + String.format("%.2f", maliyetD[varis.getPlaka() - 1]));
					return maliyetD[varis.getPlaka() - 1];
				}
				sira.add(araSehir);
			}
		}

		for (siraIndex = 0; siraIndex < sira.size(); siraIndex++) {
			Sehir araSehir = sira.get(siraIndex);
			double maliyet;
			for (int i = 0; i < DosyaIslem.komsuluk[araSehir.getPlaka() - 1].length; i++) {
				Sehir sonrakiSehir = DosyaIslem.plakadanSehirBul(DosyaIslem.komsuluk[araSehir.getPlaka() - 1][i]);
				if (sonrakiSehir == varis)
					maliyet = araSehir.maliyetHesap(sonrakiSehir, 2);
				else
					maliyet = araSehir.maliyetHesap(sonrakiSehir, 1);
				if (araSehir.aciHesap(sonrakiSehir, 0) <= 80 - yolcu
						&& maliyet + maliyetD[araSehir.getPlaka() - 1] < maliyetD[sonrakiSehir.getPlaka() - 1]
						&& maliyet + maliyetD[araSehir.getPlaka() - 1] < maliyetD[varis.getPlaka() - 1]) {
					System.out.println(sonrakiSehir.getIsim() + " Maliyet: "
							+ String.format("%.2f", (maliyet + maliyetD[araSehir.getPlaka() - 1])));
					sonrakiSehir.gidilenYol = new int[araSehir.gidilenYol.length + 1];
					// geldiği yol
					for (int j = 0; j < araSehir.gidilenYol.length; j++)
						sonrakiSehir.gidilenYol[j] = araSehir.gidilenYol[j];
					sonrakiSehir.gidilenYol[araSehir.gidilenYol.length] = araSehir.getPlaka();

					maliyetD[sonrakiSehir.getPlaka() - 1] = maliyet + maliyetD[araSehir.getPlaka() - 1];
					// varışa geldiyse
					if (sonrakiSehir == varis)
						continue;
					sira.add(sonrakiSehir);
				}
			}
		}

		if (maliyetD[varis.getPlaka() - 1] == 999999) {
			System.out.println("Şehre gidilemiyor!");
			cizimYolu = new int[0];
			return 999999;
		}
		System.out.println("Son Maliyet: " + String.format("%.2f", maliyetD[varis.getPlaka() - 1]));
		System.out.println("Gidilen yol:");
		for (int i = 0; i < varis.gidilenYol.length; i++)
			System.out.print(varis.gidilenYol[i] + ", ");
		System.out.println(varis.getPlaka());

		cizimYolu = new int[varis.gidilenYol.length + 1];
		for (int i = 0; i < varis.gidilenYol.length; i++)
			cizimYolu[i] = varis.gidilenYol[i];
		cizimYolu[cizimYolu.length - 1] = varis.getPlaka();

		return maliyetD[varis.getPlaka() - 1];
	}

	public void maksimumKar(Sehir kalkis, Sehir varis, double masraf, double bilet) {
		int kar_yolcuSayisi = 0;
		double max = 0;
		System.out.println("5-50 yolcu arası hesaplama yapılıyor...");
		for (int yolcuSayisi = 5; yolcuSayisi <= 50; yolcuSayisi++) {
			double maliyet = minMaliyet(kalkis, varis, yolcuSayisi);
			// bu yolcu sayısıyla şehre gidilemiyorsa kâr hesabına katma
			if (maliyet == 999999)
				continue;
			double temp = (bilet * yolcuSayisi) - (maliyet * masraf);
			if (kar_yolcuSayisi == 0 || temp > max) {
				max = temp;
				kar_yolcuSayisi = yolcuSayisi;
			}
		}
		if (kar_yolcuSayisi == 0) {
			System.out.println("Şehre ulaşılamıyor!");
			return;
		}
		System.out.println("\n=== SONUÇLAR ===");
		System.out.println("Maksimum kâr: " + String.format("%.2f", max) + " TL");
		System.out.println("Maksimum kâr için yolcu sayısı: " + kar_yolcuSayisi);
		DosyaIslem.maksimumKarYaz(kalkis, varis, kar_yolcuSayisi);
	}

	public void elliKar(Sehir kalkis, Sehir varis, double masraf) {
		double fiyat[] = new double[5];
		int j = 0;
		System.out.println("10, 20, 30, 40, 50 yolcu için hesaplama yapılıyor...");
		for (int i = 10; i <= 50; i += 10) {
			fiyat[j] = masraf * minMaliyet(kalkis, varis, i) / i;
			j++;
		}
		j = 0;
		System.out.println("\n=== %50 KÂR HESAPLAMASI SONUÇLARI ===");
		for (int i = 10; i <= 50; i += 10) {
			System.out.println(i + " kişi için " + String.format("%.2f", fiyat[j]) + " TL alınmalı");
			j++;
		}
		DosyaIslem.elliKarYaz(kalkis, varis);
	}
}