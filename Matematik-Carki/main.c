#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>

/* MSVC ve tum derleyiciler: VLA yerine sabit ust sinir */
#define MC_MAX_N 32

static void cark(void);
static void ozdegerbul(int n, float matris[][MC_MAX_N], double ozdeger[]);
static void schur(int n, float matris[][MC_MAX_N], double ozdeger[]);
static void ozvektorbul(int n, float matris[][MC_MAX_N], double ozdeger[]);
static void nilpotent(int n);

int main()
{
    srand((unsigned int)time(NULL));
    cark();
    return 0;
}

static void cark(void)
{
    int rastgele, donus_sayisi;
    int i, j, n;
    char* islemler[] = {"Oz Deger Bul", "Shur Teoremi", "Oz Vektor Bul", "Nilpotent Matris"};

    printf("Cark kac defa donsun: ");
    scanf("%d", &donus_sayisi);

    for(i = 0; i<donus_sayisi; i++) {
        printf("Cark donuyor");
        rastgele = rand() % 242;
        printf("Rastgele sayiniz: %d\n", rastgele);
    }

    rastgele = rastgele %4;
    printf("Secilen sayi:%d \n", rastgele);
    printf("Secilen islem:\"%s\" \n", islemler[rastgele]);

    printf("Matris boyutu icin bir n sayisi giriniz: ");
    scanf("%d", &n);

    if (n < 1 || n > MC_MAX_N) {
        printf("Hata: n degeri 1 ile %d arasinda olmalidir.\n", MC_MAX_N);
        return;
    }

    float matris[MC_MAX_N][MC_MAX_N];
    double ozdeger[MC_MAX_N];

    if(rastgele == 3)
    {
        nilpotent(n);
        return ;
    }

    for(i=0; i<n; i++) {
        for(j=0; j<n; j++) {
            printf("[%d][%d]: ", i, j);
            scanf("%f", &matris[i][j]);
        }
    }

    for(i=0; i<n; i++) {
        for(j=0; j<n; j++) {
            printf("%2d ", (int)matris[i][j]);
        }
        printf("\n");
    }


    ozdegerbul(n, matris, ozdeger);

    if(rastgele == 1) {
        schur(n, matris, ozdeger);
    }
    else if(rastgele == 2)
    {
        ozvektorbul(n, matris, ozdeger);
    }

}

static void ozdegerbul(int n, float matris[][MC_MAX_N], double ozdeger[])
{
    int i, j, k;

    if(n==1) {
        ozdeger[0] = matris[0][0];
    }

    if(n==2) {
//                        kok  b2                               - (4ac) (a=1)
        float kok_delta = sqrt((pow(matris[0][0]+matris[1][1],2)) - (4*(matris[0][0]*matris[1][1] - matris[0][1]*matris[1][0])));
     //   if (kok_delta < 0 ) printf("Uyari kokler irrasyonel sayilardir\n");
        ozdeger[0] = ((matris[0][0] +matris[1][1]) -kok_delta) / 2;
        ozdeger[1] = ((matris[0][0] +matris[1][1]) +kok_delta) / 2;
    }

    else if(n==3) {
        float a, b, matris_det;
		float trA=0, trX=0;
        int toplam = 0;

        float kare_matris[MC_MAX_N][MC_MAX_N];

        /// Matrisini Tr si
        ///Kosegenler toplamı
        trA = 0;
        for(i=0; i<n; i++) {
            trA += matris[i][i];
        }

        matris_det = ((matris[0][0] * matris[1][1] * matris[2][2]) + (matris[1][0] * matris[2][1] * matris[0][2]) + (matris[2][0] * matris[0][1] * matris[1][2]) - (matris[0][2] * matris[1][1] * matris[2][0]) - (matris[1][2] * matris[2][1] * matris[0][0]) - (matris[2][2] * matris[0][1] * matris[1][0]) );

        a = -1 * trA;

        for (i=0; i<n; i++) {
            for (j=0; j<n; j++) {
                toplam = 0;
                for (k=0; k<n; k++) {
                    toplam  += matris[i][k]*matris[k][j];
                }

            kare_matris[i][j] = toplam;
            }
        }

        trX = 0;
        for(i=0; i<n; i++) {
            trX += kare_matris[i][i];
        }

        b = ((trA * trA) - trX) / (float)2;

        double s, q, r, t, x1, x2, x3;

        q = (3 * b - ( a * a )) / 9;
        r = ((9 * a * b) - (27 * (-1 * matris_det)) - (2 * a * a * a)) / 54;
        s = pow(fabs(r + sqrt(fabs((pow(q,3)) + (pow(r,2))))), 0.33334);
        t = pow(fabs(r - sqrt(fabs((pow(q,3)) + (r * r)))),    0.33334);

        x1 = s + t - ( a / 3 );
        x2 = -1 * ( (s + t) / 2 ) - ( a / 3  ) + (float)0.8660 * (s - t);
        x3 = -1 * ( (s + t) / 2 ) - ( a / 3 ) - (float)0.8660 * (s - t);

        ozdeger[0] = x1;
        ozdeger[1] = x2;
        ozdeger[2] = x3;
    }

    for(i=0; i<n; i++)
    {
        printf("ozdeger %d: %f\n",i+1,  ozdeger[i]);
    }
    FILE* ozdegertxt;
    ozdegertxt = fopen("ozdeger.txt", "w");
    fputs("Matris: \n", ozdegertxt);
    for(i=0; i<n; i++) {
        for(j=0; j<n; j++)
        {
            fprintf(ozdegertxt, "%2d ", (int)matris[i][j]);
        }
        fputs("\n", ozdegertxt);
    }
    //fputs("Delta: %d" + kok_delta, ozdegertxt);
    fputs("Ozdegerler: ", ozdegertxt);
    for(i=0; i<n; i++) {
        fprintf(ozdegertxt, "%f ", ozdeger[i]);
    }
    fclose(ozdegertxt);
}

static void schur(int n, float matris[][MC_MAX_N], double ozdeger[])
{
    double oz_toplam=0, kose_toplam=0;
    int i;
    FILE* schurtxt;

    // Köşegen elemanlarının karelerinin toplamı
    for(i=0; i<n; i++) {
        kose_toplam += pow(matris[i][i], 2);
    }

    // Özdeğer karelerinin toplamı
    for(i=0; i<n; i++) {
        oz_toplam += pow(ozdeger[i], 2);
    }

    schurtxt = fopen("schur.txt", "w");
    printf("\nSchur Teoremi Sonuclari:\n");
    printf("Ozdeger karelerinin toplami: %.6f\n", oz_toplam);
    printf("Kosegen kareleri toplami: %.6f\n", kose_toplam);
    fprintf(schurtxt, "Ozdeger karelerinin toplamı: %.6f\n", oz_toplam);
    fprintf(schurtxt, "Kosegen kareleri toplamı: %.6f\n", kose_toplam);

    if(kose_toplam > oz_toplam) {
        printf("Kosegen karelerinin toplami daha fazladir\n");
        fprintf(schurtxt, "Kosegen karelerinin toplamı daha fazladır\n");
    }
    else if(kose_toplam < oz_toplam){
        printf("Ozdeger karelerinin toplami daha fazladir\n");
        fprintf(schurtxt, "Ozdeger karelerinin toplamı daha fazladır\n");
    }
    else {
        printf("Her iki toplam da esittir\n");
        fprintf(schurtxt, "Her iki toplam da esittir\n");
    }
    fclose(schurtxt);
}

static void ozvektorbul(int n, float matris[][MC_MAX_N], double ozdeger[])
{
    int i, j, k;
    float temp_matris[MC_MAX_N][MC_MAX_N];
    
    printf("\nOz Vektorler:\n");
    printf("Not: Bu basit bir implementasyondur. Karmaşık özdeğerler için Gauss eliminasyon kullanılmalıdır.\n\n");
    
    for(k = 0; k < n; k++) {
        printf("Ozdeger %.6f icin oz vektor: ", ozdeger[k]);

        // (A - λI) matrisi oluştur
        for(i = 0; i < n; i++) {
            for(j = 0; j < n; j++) {
                temp_matris[i][j] = matris[i][j];
                if(i == j) {
                    temp_matris[i][j] -= ozdeger[k];
                }
            }
        }

        // Basit çözüm: 2x2 veya 3x3 için
        if(n == 2) {
            // 2x2 için: (A-λI)x = 0
            // İlk satırı kullanarak çöz
            if(fabs(temp_matris[0][0]) > 1e-6 || fabs(temp_matris[0][1]) > 1e-6) {
                printf("(");
                if(fabs(temp_matris[0][0]) < 1e-6) {
                    printf("1, 0");
                } else if(fabs(temp_matris[0][1]) < 1e-6) {
                    printf("0, 1");
                } else {
                    printf("1, %.6f", -temp_matris[0][0] / temp_matris[0][1]);
                }
                printf(")");
            } else {
                printf("(1, 0)");
            }
        }
        else if(n == 3) {
            // 3x3 için basit yaklaşım
            printf("(");
            printf("1, ");
            if(fabs(temp_matris[0][1]) > 1e-6) {
                printf("%.6f, ", -temp_matris[0][0] / temp_matris[0][1]);
            } else {
                printf("0, ");
            }
            printf("0");
            printf(")");
        }
        else {
            printf("(Hesaplanamadi - Sadece 2x2 ve 3x3 matrisler destekleniyor)");
        }
        
        printf("\n");
    }
}

static void nilpotent(int n)
{
    int i, j, k, h;
    int var = 0, nilpotent_sayi = 0;
    int nil_matris[MC_MAX_N][MC_MAX_N], yeni_matris[MC_MAX_N][MC_MAX_N], sonuc[MC_MAX_N][MC_MAX_N];
    FILE* nilpotenttxt;

    // Rastgele matris oluştur
    for(i=0; i<n; i++) {
        for(j=0; j<n; j++) {
            nil_matris[i][j] = rand()%31-15;
        }
    }

    // İlk matrisi kopyala
    for(i=0; i<n; i++) {
        for(j=0; j<n; j++) {
            yeni_matris[i][j] = nil_matris[i][j];
        }
    }
    nilpotenttxt = fopen("nilpotent.txt", "w");

    printf("Uretilen Matris (A):\n");
    fprintf(nilpotenttxt, "Uretilen Matris (A):\n");
    for(i=0; i<n; i++) {
        for(j=0; j<n; j++) {
            printf("%7d ", nil_matris[i][j]);
            fprintf(nilpotenttxt, "%7d ", nil_matris[i][j]);
        }
        printf("\n");
        fprintf(nilpotenttxt, "\n");
    }
    printf("\n");
    fprintf(nilpotenttxt, "\n");

    // A^k hesaplamaları (k = 1'den n'ye kadar)
    for(h=1; h<=n; h++) {
        // Matris çarpımı: sonuc = yeni_matris * nil_matris
        for(i=0; i<n; i++) {
            for(j=0; j<n; j++) {
                int eleman = 0;
                for(k=0; k<n; k++) {
                    eleman += yeni_matris[i][k] * nil_matris[k][j];
                }
                sonuc[i][j] = eleman;
            }
        }

        // Sıfır matris kontrolü
        int sifir = 0;
        for(i=0; i<n; i++) {
            for(j=0; j<n; j++) {
                if(sonuc[i][j] == 0) {
                    sifir++;
                }
            }
        }

        printf("A^%d:\n", h+1);
        fprintf(nilpotenttxt, "A^%d:\n", h+1);
        for(i=0; i<n; i++) {
            for(j=0; j<n; j++) {
                printf("%7d ", sonuc[i][j]);
                fprintf(nilpotenttxt, "%7d ", sonuc[i][j]);
            }
            printf("\n");
            fprintf(nilpotenttxt, "\n");
        }
        printf("\n");
        fprintf(nilpotenttxt, "\n");

        // Eğer sıfır matris ise
        if(sifir == n*n) {
            var = 1;
            nilpotent_sayi = h + 1;
            break;
        }

        // Sonuc'u bir sonraki iterasyon için yeni_matris'e kopyala
        for(i=0; i<n; i++) {
            for(j=0; j<n; j++) {
                yeni_matris[i][j] = sonuc[i][j];
            }
        }
    }

    if(var == 0) {
        printf("Nilpotent Yoktur\n");
        fprintf(nilpotenttxt, "Nilpotent Yoktur\n");
    }
    else {
        printf("Nilpotent Vardir\nDegeri (k): %d\n", nilpotent_sayi);
        fprintf(nilpotenttxt, "Nilpotent Vardir\nDegeri (k): %d\n", nilpotent_sayi);
    }
    fclose(nilpotenttxt);
}