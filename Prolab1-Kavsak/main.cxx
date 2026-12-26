#include "graphics.h"
#include <iostream>
#include <math.h>
#include <time.h>
#include <stdlib.h>                
#include <ctype.h>   
#include <cstring>
#include <stdio.h>
#include <string.h>

void ilkekran();

bool kontrol = true;
bool kontrolcikis = true;

void ekran1();
void ekran2();

void matrisHesap();
void iterasyon();
void matris(float x1, float x2, float x3, float x4);

void girisekrani();

const char *resim = "Yollar.jpg";
const char *yol1 = "Yol1.jpg";
const char *yol2 = "Yol2.jpg";
const char *basayolu = "SecT.JPG";

const char *kayanbildiri = "Lütfen Haritalardan Birini Seçiniz. ( İki Giriş İki Çıkış Girmeniz Rica Olunur. )";
const char *birincimap = "Lütfen İki Giriş Ve Çıkış Yollarını Seçiniz..";
const char *ikincimap = "Lütfen İki Giriş Ve Çıkış Yolu Seçiniz..";

using namespace std; 

// Hatali giriste (or. sayi yerine harf) cin takilip sonsuz donguye girmesin.
template <class T>
static void oku(T &deger)
{
	while (!(cin >> deger))
	{
		if (cin.eof())
			exit(0);
		cin.clear();
		cin.ignore(10000, '\n');
		cout << " Gecerli Bir Girdi Giriniz..." << endl;
	}
}

int main()
{
	int haritasecim;

	char girisharitabir_bir, girisharitabir_iki, cikisharitabir_bir, cikisharitabir_iki;
	
	char girisharitaiki_bir, girisharitaiki_iki, cikisharitaiki_bir, cikisharitaiki_iki;

	int X, T, Z, Y;

	int a, b, c, d;
	

	//------------------------------------------------
	initwindow(1200, 700, "----- PROLAB -----");
	cout << " \n\t- Merhaba Hosgeldiniz - \n\n";
	cout << "Lutfen Harita Seciminizi Yapiniz :\nSeciminiz : ";
	girisekrani();
	delay(1500);
	cleardevice();
	ilkekran();
	//------------------------------------------------
	/*
	*Buraya Kadarki Bölümde İlk Açılış İşlemleri Yapıldı...
	*/
	//------------------------------------------------

	oku(haritasecim);

	if (haritasecim == 1)
	{
		cleardevice();
		settextstyle(1, HORIZ_DIR, 1);
		ekran1();
		cout << "Giris Yollarini Seciniz : \n";
		outtextxy(680, 20, "<-----::OUTPOT::----->");
		//----------------------------------------------------------GİRİŞLER BURDAN
		cout << "Birinci Giris : ";
		oku(girisharitabir_bir);
		cout << endl;

		outtextxy(600, 50, " - Birinci Giriş Girildi.");

		cout << "Ikinci Giris : ";
		oku(girisharitabir_iki);
		cout << endl;
		outtextxy(600, 75, " - İkinci Giriş Girildi.");

		while (kontrol == true)
		{
			if (girisharitabir_bir == 'T' && girisharitabir_iki != 'T' ||
				girisharitabir_bir == 'T' && girisharitabir_iki == 'X' ||
				girisharitabir_bir == 'T' && girisharitabir_iki == 'Y' ||
				girisharitabir_bir == 'T' && girisharitabir_iki == 'Z' ||

				girisharitabir_bir == 'X' && girisharitabir_iki == 'T' ||
				girisharitabir_bir == 'X' && girisharitabir_iki != 'X' ||
				girisharitabir_bir == 'X' && girisharitabir_iki == 'Y' ||
				girisharitabir_bir == 'X' && girisharitabir_iki == 'Z' ||

				girisharitabir_bir == 'Y' && girisharitabir_iki == 'T' ||
				girisharitabir_bir == 'Y' && girisharitabir_iki == 'X' ||
				girisharitabir_bir == 'Y' && girisharitabir_iki != 'Y' ||
				girisharitabir_bir == 'Y' && girisharitabir_iki == 'Z' ||

				girisharitabir_bir == 'Z' && girisharitabir_iki == 'T' ||
				girisharitabir_bir == 'Z' && girisharitabir_iki == 'X' ||
				girisharitabir_bir == 'Z' && girisharitabir_iki == 'Y' ||
				girisharitabir_bir == 'Z' && girisharitabir_iki != 'Z' 	)
			{
				if (girisharitabir_bir == 'T')
				{
					//BURADA GİRİŞ 1 T SEÇİLDİ.
					cout << "GIRIS 1 " << girisharitabir_bir << " SECILDI" << endl;
				

				}
				if (girisharitabir_bir == 'X')
				{
					//BURADA GİRİŞ 1 X SEÇİLDİ.
					cout << "GIRIS 1 " << girisharitabir_bir << " SECILDI" << endl;

				}
				if (girisharitabir_bir == 'Y')
				{
					//BURADA GİRİŞ 1 Y SEÇİLDİ.
					cout << "GIRIS 1 " << girisharitabir_bir << " SECILDI" << endl;

				}
				if (girisharitabir_bir == 'Z')
				{
					//BURADA GİRİŞ 1 Z SEÇİLDİ.
					cout << "GIRIS 1 " << girisharitabir_bir << " SECILDI" << endl;

				}
				if (girisharitabir_iki == 'T')
				{
					//BURADA GİRİŞ 2 T SEÇİLDİ.
					cout << "GIRIS 2 " << girisharitabir_iki << " SECILDI" << endl;

				}
				if (girisharitabir_iki == 'X')
				{
					//BURADA GİRİŞ 2 X SEÇİLDİ.
					cout << "GIRIS 2 " << girisharitabir_iki << " SECILDI" << endl;

				}
				if (girisharitabir_iki == 'Y')
				{
					//BURADA GİRİŞ 2 Y SEÇİLDİ.
					cout << "GIRIS 2 " << girisharitabir_iki << " SECILDI" << endl;

				}
				if (girisharitabir_iki == 'Z')
				{
					//BURADA GİRİŞ 2 Z SEÇİLDİ.
					cout << "GIRIS 2 " << girisharitabir_iki << " SECILDI" << endl;

				}
				
				kontrol = false;
				break;
			}
			else
			{
				cout << " Gecerli Bir Girdi Giriniz..." << endl;
				cout << "Birinci Giris....:";
				oku(girisharitabir_bir);
				cout << endl;
				cout << "Ikinci Giris....:";
				oku(girisharitabir_iki);
			}
		}
		//--------------------------------------------------------------------------
		//-----------------------------------------------------------ÇIKIŞLAR BURDAN 
		cout << "Birinci Cikis : ";
		oku(cikisharitabir_bir);
		cout << endl;

		outtextxy(600, 100, " - Birinci Çıkış Girildi.");
				
		cout << "Ikinci Cikis : ";
		oku(cikisharitabir_iki);
		cout << endl;

		outtextxy(600, 125, " - İkinci Çıkış Girildi.");
				
		while (kontrolcikis == true)
		{
			if (cikisharitabir_bir == 'T' && cikisharitabir_iki != 'T' ||
				cikisharitabir_bir == 'T' && cikisharitabir_iki == 'X' ||
				cikisharitabir_bir == 'T' && cikisharitabir_iki == 'Y' ||
				cikisharitabir_bir == 'T' && cikisharitabir_iki == 'Z' ||

				cikisharitabir_bir == 'X' && cikisharitabir_iki == 'T' ||
				cikisharitabir_bir == 'X' && cikisharitabir_iki != 'X' ||
				cikisharitabir_bir == 'X' && cikisharitabir_iki == 'Y' ||
				cikisharitabir_bir == 'X' && cikisharitabir_iki == 'Z' ||

				cikisharitabir_bir == 'Y' && cikisharitabir_iki == 'T' ||
				cikisharitabir_bir == 'Y' && cikisharitabir_iki == 'X' ||
				cikisharitabir_bir == 'Y' && cikisharitabir_iki != 'Y' ||
				cikisharitabir_bir == 'Y' && cikisharitabir_iki == 'Z' ||

				cikisharitabir_bir == 'Z' && cikisharitabir_iki == 'T' ||
				cikisharitabir_bir == 'Z' && cikisharitabir_iki == 'X' ||
				cikisharitabir_bir == 'Z' && cikisharitabir_iki == 'Y' ||
				cikisharitabir_bir == 'Z' && cikisharitabir_iki != 'Z')
			{
				if (cikisharitabir_bir == 'T')
				{
					//BURADA ÇIKIŞ 1 T SEÇİLDİ.
					cout << "CIKIS 1 " << cikisharitabir_bir << " SECILDI" << endl;

				}
				if (cikisharitabir_bir == 'X')
				{
					//BURADA ÇIKIŞ 1 X SEÇİLDİ.
					cout << "CIKIS 1 " << cikisharitabir_bir << " SECILDI" << endl;

				}
				if (cikisharitabir_bir == 'Y')
				{
					//BURADA ÇIKIŞ 1 Y SEÇİLDİ.
					cout << "CIKIS 1 " << cikisharitabir_bir << " SECILDI" << endl;

				}
				if (cikisharitabir_bir == 'Z')
				{
					//BURADA ÇIKIŞ 1 Z SEÇİLDİ.
					cout << "CIKIS 1 " << cikisharitabir_bir << " SECILDI" << endl;

				}
				if (cikisharitabir_iki == 'T')
				{
					//BURADA ÇIKIŞ 2 T SEÇİLDİ.
					cout << "CIKIS 2 " << cikisharitabir_iki << " SECILDI" << endl;

				}
				if (cikisharitabir_iki == 'X')
				{
					//BURADA ÇIKIŞ 2 X SEÇİLDİ.
					cout << "CIKIS 2 " << cikisharitabir_iki << " SECILDI" << endl;

				}
				if (cikisharitabir_iki == 'Y')
				{
					//BURADA ÇIKIŞ 2 Y SEÇİLDİ.
					cout << "CIKIS 2 " << cikisharitabir_iki << " SECILDI" << endl;

				}
				if (cikisharitabir_iki == 'Z')
				{
					//BURADA ÇIKIŞ 2 Z SEÇİLDİ.
					cout << "CIKIS 2 " << cikisharitabir_iki << " SECILDI" << endl;

				}
				kontrolcikis = false;
				break;
			}
			else
			{
				cout << " Gecerli Bir Girdi Giriniz..." << endl;
				cout << "Birinci Cikis....:" << endl;
				oku(cikisharitabir_bir);
				cout << "Ikinci cikis....:" << endl;
				oku(cikisharitabir_iki);
			}

			
		}
		//---------------------------------------------------------------------------

		cout << "Secilen Yon A Yonu" << endl;

		for (int i = 0; i < 360; i++)
		{
			arc(288, 288, 10, 100, 150);
			delay(50);
		}
		/*
		A yönünde bir ok oynat
		*/

		cout << "Girislerdeki Arac Miktarlarini Giriniz : " << endl;

		cout << "T : ";
		oku(T);
		cout << endl;
		//outtextxy(,,);
	
		cout << "X : ";
		oku(X);
		cout << endl;
		//outtextxy(,,);

		cout << "Y : ";
		oku(Y);
		cout << endl;
		//outtextxy(,,);

		cout << "Z : ";
		oku(Z);
		cout << endl;
		//outtextxy(,,);

		cout << "Yollarin Yogunluklarini Giriniz :" << endl;

		cout << "a : ";
		oku(a);
		cout << endl;
	
		cout << "b : ";
		oku(b);
		cout << endl;
	
		cout << "d : ";
		oku(d);
		cout << endl;
	
		cout << "c : ";
		oku(c);
		cout << endl;
			












	}	

	if (haritasecim == 2)
	{
		cleardevice();
		ekran2();
		cout << "Giris Yollarini Seciniz : \n";

		cout << "Birinci Giris :";
		oku(girisharitaiki_bir);

		cout << "Ikinci Giris :";
		oku(girisharitaiki_iki);
	}
	
	getch();
	return 0;
}

void ekran1()
{
	readimagefile(yol1, 0, 0, 581, 610);
	settextstyle(1, HORIZ_DIR, 1);
	line(590, 0, 590, 600);
	for (int frame = 1100; frame <= 1100; frame--)
	{
		outtextxy(frame, 630, birincimap);
		delay(5);
		if (frame == 30)
		{
			break;
		}
	}
}

void ekran2()
{
	readimagefile(yol2, 0, 0, 533, 610);
	settextstyle(1, HORIZ_DIR, 1);
	line(590, 0, 590, 600);
	for (int frame = 1100; frame <= 1100; frame--)
	{
		outtextxy(frame, 630, ikincimap);
		delay(5);
		if (frame == 30)
		{
			break;
		}
	}
}

void girisekrani()
{
	settextstyle(5, HORIZ_DIR, 6);
	for (int yukseklik = 230; yukseklik < 380; yukseklik++)
	{
		outtextxy(200, yukseklik, "HOSGELDINIZ / WELCOME");
		delay(10);
	}
}

void ilkekran()
{
	readimagefile(resim, 0, 0, 1200, 700);
	settextstyle(5, HORIZ_DIR, 5);
	outtextxy(750, 50, "HARITA 2");
	outtextxy(230, 50, "HARITA 1");
	line(590, 0, 590, 600);

	settextstyle(1, HORIZ_DIR, 1);
	for (int frame = 1100; frame <= 1100; frame--)
	{
		outtextxy(frame, 630, kayanbildiri);
		delay(5);
		if (frame == 30)
		{
			break;
		}
	}
}

void matrisHesap()
{
	int birinciSayac, ikinciSayac, ucuncuSayac, matrisBoyutu;
	float matris[20][20], geciciDegisken, sonuclarDizisi[10];

	std::cout << "\nMatrisin boyutunu giriniz: ";
	if (!(std::cin >> matrisBoyutu) || matrisBoyutu < 1 || matrisBoyutu > 9)
		return;

	for (birinciSayac = 1; birinciSayac <= matrisBoyutu; birinciSayac++)
	{
		for (ikinciSayac = 1; ikinciSayac <= (matrisBoyutu + 1); ikinciSayac++)
		{
			std::cout << " matris[" << birinciSayac << "][" << ikinciSayac << "]:";
			if (!(std::cin >> matris[birinciSayac][ikinciSayac]))
				return;
		}
	}
	/* Now finding the elements of diagonal matrix */
	for (ikinciSayac = 1; ikinciSayac <= matrisBoyutu; ikinciSayac++)
	{
		for (birinciSayac = 1; birinciSayac <= matrisBoyutu; birinciSayac++)
		{
			if (birinciSayac != ikinciSayac)
			{
				geciciDegisken = matris[birinciSayac][ikinciSayac] / matris[ikinciSayac][ikinciSayac];
				for (ucuncuSayac = 1; ucuncuSayac <= matrisBoyutu + 1; ucuncuSayac++)
				{
					matris[birinciSayac][ucuncuSayac] = matris[birinciSayac][ucuncuSayac] - geciciDegisken * matris[ikinciSayac][ucuncuSayac];
				}
			}
		}
	}
	std::cout << "\nCozum:\n";
	for (birinciSayac = 1; birinciSayac <= matrisBoyutu; birinciSayac++)
	{
		sonuclarDizisi[birinciSayac] = matris[birinciSayac][matrisBoyutu + 1] / matris[birinciSayac][birinciSayac];
		std::cout << "\n sonuclarDizisi" << birinciSayac << "=" << sonuclarDizisi[birinciSayac] << "\n";
	}
}

void matris(float x1, float x2, float x3, float x4)// gauss jordan için eliminisyar
{

	float yeniX1 = 0;
	float yeniX2 = 0;
	float yeniX3 = 0;
	float yeniX4 = 0;
	float b1bolen = 1;
	float b2bolen = 1;

	yeniX1 = x1 / x1;
	yeniX2 = x2 / yeniX1;
	b1bolen = b1bolen / x1;

	yeniX3 = x3 - yeniX1 * x3;
	yeniX4 = x4 - yeniX2 * x3;// bilinmeyenleri çözmek için katsayıları veriyor
	b2bolen = b2bolen - b1bolen * x3;

	yeniX3 = yeniX3 / yeniX4;
	b2bolen = b2bolen / yeniX4;
	yeniX4 = yeniX4 / yeniX4;
	b1bolen = b1bolen - yeniX2 * b2bolen;
	yeniX2 = yeniX2 - yeniX2 * yeniX4;
}

void iterasyon()
{
	int kontrol[4][2];
	for (int i = 0; i < 4; i++)
	{
		for (int j = 0; j < 2; j++)
		{
			cin >> kontrol[i][j];
		}

	} // bütün değerler  girildi.
	int sayac = 0;
	for (int i = 0; i <4; i++)
	{
		for (int j = 0; j <2; j++)
		{

			if (i == -1 && i == j)
			{
				sayac = 1;
			}

		}
	}

}
