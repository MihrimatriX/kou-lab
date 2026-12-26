#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>
#ifdef _WIN32
#include <windows.h>
#include <conio.h>
#endif

/* MSVC ve tum derleyiciler: VLA yerine sabit ust sinir */
#define MC_MAX_N 32

static void cark(void);
static void ozdegerbul(int n, float matris[][MC_MAX_N], double ozdeger[], double sanal[]);
static void schur(int n, float matris[][MC_MAX_N], double ozdeger[], double sanal[]);
static void ozvektorbul(int n, float matris[][MC_MAX_N], double ozdeger[], double sanal[]);
static void nilpotent(int n);

int main()
{
#ifdef _WIN32
    SetConsoleOutputCP(65001);
#endif
    srand((unsigned int)time(NULL));
    cark();
#ifdef _WIN32
    /* Cift tiklamayla acildiysa sonuc gorulmeden pencere kapanmasin. */
    {
        DWORD pid;
        if (GetConsoleProcessList(&pid, 1) == 1) {
            printf("\nKapatmak icin bir tusa basin...");
            fflush(stdout);
            _getch();
        }
    }
#endif
    return 0;
}

/* Satirin kalanini atar; girdi bittiyse programi kapatir. */
static void satiri_temizle(void)
{
    int c;
    while((c = getchar()) != '\n') {
        if(c == EOF) exit(0);
    }
}

/* alt-ust araliginda bir tam sayi okuyana kadar sorar. */
static int tam_sayi_oku(const char* soru, int alt, int ust)
{
    int deger;
    for(;;) {
        printf("%s", soru);
        if(scanf("%d", &deger) == 1 && deger >= alt && deger <= ust) {
            return deger;
        }
        satiri_temizle();
        printf("Hata: %d ile %d arasinda bir tam sayi giriniz.\n", alt, ust);
    }
}

static void cark(void)
{
    int rastgele = 0, donus_sayisi;
    int i, j, n;
    const char* islemler[] = {"Oz Deger Bul", "Shur Teoremi", "Oz Vektor Bul", "Nilpotent Matris"};

    donus_sayisi = tam_sayi_oku("Cark kac defa donsun: ", 1, 1000);

    for(i = 0; i<donus_sayisi; i++) {
        printf("Cark donuyor");
        rastgele = rand() % 242;
        printf("Rastgele sayiniz: %d\n", rastgele);
    }

    rastgele = rastgele %4;
    printf("Secilen sayi:%d \n", rastgele);
    printf("Secilen islem:\"%s\" \n", islemler[rastgele]);

    /* Ozdeger formulleri yalnizca 1x1, 2x2 ve 3x3 icin yazili */
    n = tam_sayi_oku("Matris boyutu icin bir n sayisi giriniz: ", 1, rastgele == 3 ? MC_MAX_N : 3);

    float matris[MC_MAX_N][MC_MAX_N];
    double ozdeger[MC_MAX_N], sanal[MC_MAX_N];

    if(rastgele == 3)
    {
        nilpotent(n);
        return ;
    }

    for(i=0; i<n; i++) {
        for(j=0; j<n; j++) {
            printf("[%d][%d]: ", i, j);
            while(scanf("%f", &matris[i][j]) != 1) {
                satiri_temizle();
                printf("Lutfen bir sayi giriniz.\n[%d][%d]: ", i, j);
            }
        }
    }

    for(i=0; i<n; i++) {
        for(j=0; j<n; j++) {
            printf("%2d ", (int)matris[i][j]);
        }
        printf("\n");
    }


    ozdegerbul(n, matris, ozdeger, sanal);

    if(rastgele == 1) {
        schur(n, matris, ozdeger, sanal);
    }
    else if(rastgele == 2)
    {
        ozvektorbul(n, matris, ozdeger, sanal);
    }

}

/* Ozdegerlerin gercel kismi ozdeger, sanal kismi sanal dizisine yazilir. */
static void ozdegerbul(int n, float matris[][MC_MAX_N], double ozdeger[], double sanal[])
{
    int i, j, k;

    for(i=0; i<n; i++) {
        ozdeger[i] = 0;
        sanal[i] = 0;
    }

    if(n==1) {
        ozdeger[0] = matris[0][0];
    }

    if(n==2) {
//                        kok  b2                               - (4ac) (a=1)
        double iz = (double)matris[0][0] + matris[1][1];
        double delta = iz * iz - 4*((double)matris[0][0]*matris[1][1] - (double)matris[0][1]*matris[1][0]);
        if(delta >= 0) {
            ozdeger[0] = (iz - sqrt(delta)) / 2;
            ozdeger[1] = (iz + sqrt(delta)) / 2;
        }
        else { // kokler karmasik
            ozdeger[0] = ozdeger[1] = iz / 2;
            sanal[0] = -sqrt(-delta) / 2;
            sanal[1] = sqrt(-delta) / 2;
        }
    }

    else if(n==3) {
        double a, b, matris_det;
        double trA=0, trX=0;
        double toplam = 0;

        double kare_matris[MC_MAX_N][MC_MAX_N];

        /// Matrisini Tr si
        ///Kosegenler toplamı
        trA = 0;
        for(i=0; i<n; i++) {
            trA += matris[i][i];
        }

        matris_det = (((double)matris[0][0] * matris[1][1] * matris[2][2]) + ((double)matris[1][0] * matris[2][1] * matris[0][2]) + ((double)matris[2][0] * matris[0][1] * matris[1][2]) - ((double)matris[0][2] * matris[1][1] * matris[2][0]) - ((double)matris[1][2] * matris[2][1] * matris[0][0]) - ((double)matris[2][2] * matris[0][1] * matris[1][0]) );

        a = -1 * trA;

        for (i=0; i<n; i++) {
            for (j=0; j<n; j++) {
                toplam = 0;
                for (k=0; k<n; k++) {
                    toplam  += (double)matris[i][k]*matris[k][j];
                }

            kare_matris[i][j] = toplam;
            }
        }

        trX = 0;
        for(i=0; i<n; i++) {
            trX += kare_matris[i][i];
        }

        b = ((trA * trA) - trX) / 2;

        double s, q, r, t, d;

        q = (3 * b - ( a * a )) / 9;
        r = ((9 * a * b) - (27 * (-1 * matris_det)) - (2 * a * a * a)) / 54;
        d = q*q*q + r*r;
        if(fabs(d) < 1e-9 * (fabs(q*q*q) + r*r + 1e-9)) {
            d = 0; // yuvarlama hatasi cakisik kokleri karmasik gostermesin
        }

        if(d >= 0) {
            s = cbrt(r + sqrt(d));
            t = cbrt(r - sqrt(d));
            ozdeger[0] = s + t - ( a / 3 );
            ozdeger[1] = ozdeger[2] = -1 * ( (s + t) / 2 ) - ( a / 3 );
            if(d > 0) {
                sanal[1] = sqrt(3.0) / 2 * (s - t);
                sanal[2] = -1 * sanal[1];
            }
        }
        else { // uc kok de gercel
            double aci = acos(r / sqrt(-1 * q*q*q));
            double pi = acos(-1.0);
            for(i=0; i<n; i++) {
                ozdeger[i] = 2 * sqrt(-1 * q) * cos((aci + 2*pi*i) / 3) - ( a / 3 );
            }
        }
    }

    for(i=0; i<n; i++)
    {
        if(sanal[i] != 0) {
            printf("ozdeger %d: %f %+fi\n",i+1,  ozdeger[i], sanal[i]);
        }
        else {
            printf("ozdeger %d: %f\n",i+1,  ozdeger[i]);
        }
    }
    FILE* ozdegertxt;
    ozdegertxt = fopen("ozdeger.txt", "w");
    if(ozdegertxt == NULL) {
        printf("ozdeger.txt dosyasi yazilamadi.\n");
        return;
    }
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
        if(sanal[i] != 0) {
            fprintf(ozdegertxt, "%f%+fi ", ozdeger[i], sanal[i]);
        }
        else {
            fprintf(ozdegertxt, "%f ", ozdeger[i]);
        }
    }
    fclose(ozdegertxt);
}

static void schur(int n, float matris[][MC_MAX_N], double ozdeger[], double sanal[])
{
    double oz_toplam=0, kose_toplam=0;
    int i;
    FILE* schurtxt;

    // Köşegen elemanlarının karelerinin toplamı
    for(i=0; i<n; i++) {
        kose_toplam += pow(matris[i][i], 2);
    }

    // Özdeğer karelerinin toplamı (karmaşıksa mutlak değerin karesi)
    for(i=0; i<n; i++) {
        oz_toplam += pow(ozdeger[i], 2) + pow(sanal[i], 2);
    }

    schurtxt = fopen("schur.txt", "w");
    if(schurtxt == NULL) {
        printf("schur.txt dosyasi yazilamadi.\n");
        return;
    }
    printf("\nSchur Teoremi Sonuclari:\n");
    printf("Ozdeger karelerinin toplami: %.6f\n", oz_toplam);
    printf("Kosegen kareleri toplami: %.6f\n", kose_toplam);
    fprintf(schurtxt, "Ozdeger karelerinin toplamı: %.6f\n", oz_toplam);
    fprintf(schurtxt, "Kosegen kareleri toplamı: %.6f\n", kose_toplam);

    // Yuvarlama farkı "daha fazla" sayılmasın
    if(kose_toplam - oz_toplam > 1e-6 * (1 + oz_toplam)) {
        printf("Kosegen karelerinin toplami daha fazladir\n");
        fprintf(schurtxt, "Kosegen karelerinin toplamı daha fazladır\n");
    }
    else if(oz_toplam - kose_toplam > 1e-6 * (1 + oz_toplam)){
        printf("Ozdeger karelerinin toplami daha fazladir\n");
        fprintf(schurtxt, "Ozdeger karelerinin toplamı daha fazladır\n");
    }
    else {
        printf("Her iki toplam da esittir\n");
        fprintf(schurtxt, "Her iki toplam da esittir\n");
    }
    fclose(schurtxt);
}

/* (A-λI)x = 0 denkleminin sıfırdan farklı bir çözümü (n = 1, 2, 3). */
static void cozum_vektoru(int n, double m[3][3], double v[3])
{
    int i, j;
    double enbuyuk = 0;

    v[0] = 1; v[1] = 0; v[2] = 0;

    // 3x3: iki satırın vektörel çarpımı ikisine de diktir; en büyük olanı en güveniliri
    for(i = 0; n == 3 && i < 3; i++) {
        const double *p = m[i], *q = m[(i + 1) % 3];
        double c[3], boy;
        c[0] = p[1]*q[2] - p[2]*q[1];
        c[1] = p[2]*q[0] - p[0]*q[2];
        c[2] = p[0]*q[1] - p[1]*q[0];
        boy = c[0]*c[0] + c[1]*c[1] + c[2]*c[2];
        if(boy > 1e-9 && boy > enbuyuk) {
            enbuyuk = boy;
            for(j = 0; j < 3; j++) v[j] = c[j];
        }
    }

    // 2x2 ya da satırların hepsi orantılı: sıfır olmayan ilk satıra dik vektör
    for(i = 0; n > 1 && enbuyuk == 0 && i < n; i++) {
        if(fabs(m[i][0]) > 1e-5 || fabs(m[i][1]) > 1e-5) {
            v[0] = m[i][1]; v[1] = -m[i][0]; v[2] = 0;
            enbuyuk = 1;
        }
        // yalnızca üçüncü eleman doluysa (1, 0, 0) zaten çözüm
    }

    // İlk sıfır olmayan eleman 1 olacak şekilde ölçekle
    for(i = 0; i < n; i++) {
        if(fabs(v[i]) > 1e-6) {
            double bol = v[i];
            for(j = 0; j < n; j++) {
                v[j] /= bol;
                if(fabs(v[j]) < 1e-9) v[j] = 0;
            }
            break;
        }
    }
}

static void ozvektorbul(int n, float matris[][MC_MAX_N], double ozdeger[], double sanal[])
{
    int i, j, k;
    double temp_matris[3][3] = {{0}};
    double vektor[3];
    
    printf("\nOz Vektorler:\n");
    
    for(k = 0; k < n; k++) {
        if(sanal[k] != 0) {
            printf("Ozdeger %.6f %+.6fi icin oz vektor: (Hesaplanamadi - ozdeger karmasik)\n", ozdeger[k], sanal[k]);
            continue;
        }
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

        cozum_vektoru(n, temp_matris, vektor);
        printf("(");
        for(i = 0; i < n; i++) {
            printf("%s%.6g", i ? ", " : "", vektor[i]);
        }
        printf(")\n");
    }
}

static void nilpotent(int n)
{
    int i, j, k, h;
    int var = 0, nilpotent_sayi = 0;
    // Kuvvetler hızla büyüdüğü için int taşar; double kullanılır
    double nil_matris[MC_MAX_N][MC_MAX_N], yeni_matris[MC_MAX_N][MC_MAX_N], sonuc[MC_MAX_N][MC_MAX_N];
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
    if(nilpotenttxt == NULL) {
        printf("nilpotent.txt dosyasi yazilamadi.\n");
        return;
    }

    printf("Uretilen Matris (A):\n");
    fprintf(nilpotenttxt, "Uretilen Matris (A):\n");
    for(i=0; i<n; i++) {
        for(j=0; j<n; j++) {
            printf("%7.0f ", nil_matris[i][j]);
            fprintf(nilpotenttxt, "%7.0f ", nil_matris[i][j]);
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
                double eleman = 0;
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
                printf("%7.0f ", sonuc[i][j]);
                fprintf(nilpotenttxt, "%7.0f ", sonuc[i][j]);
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