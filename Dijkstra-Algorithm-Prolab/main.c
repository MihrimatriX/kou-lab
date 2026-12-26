#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <limits.h>

#ifdef _WIN32
#include <windows.h>
#include <conio.h>
/* Windows konsolu varsayilan CP437/1254 iken UTF-8 kaynakli printf bozulur. */
static void console_utf8_init(void)
{
    SetConsoleOutputCP(65001);
    SetConsoleCP(65001);
}
/* Cift tiklamayla acildiysa pencere hemen kapanmasin. */
static void pause_if_own_console(void)
{
    DWORD pid;
    if (GetConsoleProcessList(&pid, 1) == 1) {
        printf("\nKapatmak için bir tuşa basın...");
        fflush(stdout);
        _getch();
    }
}
#else
#include <locale.h>
static void console_utf8_init(void)
{
    setlocale(LC_ALL, "");
}
static void pause_if_own_console(void) {}
#endif

#define INF INT_MAX
#define MAX_CITY_NAME_LEN 64
#define MAX_CITIES 50

// Yapılar
typedef struct {
    char **cityNames;
    int cityCount;
} CityData;

typedef struct {
    int **adjacencyMatrix;
    int cityCount;
} Graph;

// Fonksiyon prototipleri
static void reverseString(char *s);
static void printPath(const char *path, const CityData *cityData);
static int findCityCode(const char *cityName, const CityData *cityData);
static int dijkstra(const Graph *graph, int source, int target, const CityData *cityData);
static void dijkstraAll(const Graph *graph, int source, const CityData *cityData);
static int loadCityData(CityData *cityData, const char *filename);
static int loadDistances(Graph *graph, const CityData *cityData, const char *filename);
static void freeCityData(CityData *cityData);
static void freeGraph(Graph *graph);
static int getValidCityCode(const CityData *cityData, const char *prompt);
static void printMenu(void);
static int getUserChoice(void);
static void clearInput(void);

// String ters çevirme fonksiyonu
static void reverseString(char *s) {
    if (s == NULL) return;
    size_t len = strlen(s);
    if (len == 0) return;
    
    size_t i = 0;
    size_t j = len - 1;
    while (i < j) {
        char tmp = s[i];
        s[i] = s[j];
        s[j] = tmp;
        i++;
        j--;
    }
}

// Yolu yazdırma fonksiyonu
static void printPath(const char *path, const CityData *cityData) {
    for (int i = 0; path[i] != '\0'; i++) {
        if (i == 0) {
            printf("%s", cityData->cityNames[path[i] - 65]);
        } else {
            printf("-%s", cityData->cityNames[path[i] - 65]);
        }
    }
}

// Şehir kodunu bulma fonksiyonu
static int findCityCode(const char *cityName, const CityData *cityData) {
    for (int i = 1; i <= cityData->cityCount; i++) {
        if (strcmp(cityData->cityNames[i], cityName) == 0) {
            return i;
        }
    }
    return 0;
}

// Optimize edilmiş Dijkstra algoritması
static int dijkstra(const Graph *graph, int source, int target, const CityData *cityData) {
    int n = graph->cityCount + 1;
    int *distance = (int*)calloc(n, sizeof(int));
    int *previous = (int*)calloc(n, sizeof(int));
    int *visited = (int*)calloc(n, sizeof(int));
    
    if (!distance || !previous || !visited) {
        printf("Bellek hatası!\n");
        free(distance);
        free(previous);
        free(visited);
        return -1;
    }
    
    // Başlangıç değerleri
    for (int i = 0; i < n; i++) {
        distance[i] = INF;
        previous[i] = -1;
        visited[i] = 0;
    }
    
    distance[source] = 0;
    
    // Ana algoritma
    for (int count = 0; count < n - 1; count++) {
        int u = -1;
        int minDist = INF;
        
        // En küçük mesafeli ziyaret edilmemiş düğümü bul
        for (int v = 1; v < n; v++) {
            if (!visited[v] && distance[v] < minDist) {
                minDist = distance[v];
                u = v;
            }
        }
        
        if (u == -1) break; // Bağlantısız graf
        
        visited[u] = 1;
        
        // Komşuları güncelle
        for (int v = 1; v < n; v++) {
            if (!visited[v] && graph->adjacencyMatrix[u][v] != INF) {
                long long alt = (long long)distance[u] + graph->adjacencyMatrix[u][v];
                if (alt < distance[v]) {
                    distance[v] = (int)alt;
                    previous[v] = u;
                }
            }
        }
    }
    
    // Yolu oluştur
    char path[MAX_CITIES];
    int pathIndex = 0;
    int current = target;
    
    while (current != -1) {
        path[pathIndex++] = (char)(current + 65);
        current = previous[current];
    }
    path[pathIndex] = '\0';
    
    reverseString(path);
    printPath(path, cityData);
    
    int result = distance[target];
    
    free(distance);
    free(previous);
    free(visited);
    
    return result;
}

// Tüm şehirlere en kısa yolu bulan fonksiyon
static void dijkstraAll(const Graph *graph, int source, const CityData *cityData) {
    int n = graph->cityCount + 1;
    int *distance = (int*)calloc(n, sizeof(int));
    int *previous = (int*)calloc(n, sizeof(int));
    int *visited = (int*)calloc(n, sizeof(int));
    
    if (!distance || !previous || !visited) {
        printf("Bellek hatası!\n");
        free(distance);
        free(previous);
        free(visited);
        return;
    }
    
    // Başlangıç değerleri
    for (int i = 0; i < n; i++) {
        distance[i] = INF;
        previous[i] = -1;
        visited[i] = 0;
    }
    
    distance[source] = 0;
    
    // Ana algoritma
    for (int count = 0; count < n - 1; count++) {
        int u = -1;
        int minDist = INF;
        
        for (int v = 1; v < n; v++) {
            if (!visited[v] && distance[v] < minDist) {
                minDist = distance[v];
                u = v;
            }
        }
        
        if (u == -1) break;
        
        visited[u] = 1;
        
        for (int v = 1; v < n; v++) {
            if (!visited[v] && graph->adjacencyMatrix[u][v] != INF) {
                long long alt = (long long)distance[u] + graph->adjacencyMatrix[u][v];
                if (alt < distance[v]) {
                    distance[v] = (int)alt;
                    previous[v] = u;
                }
            }
        }
    }
    
    // Sonuçları yazdır
    for (int i = 1; i < n; i++) {
        if (i != source) {
            printf("\n%s'e uzaklığı = %d", cityData->cityNames[i], 
                   distance[i] == INF ? -1 : distance[i]);
            
            if (distance[i] != INF) {
                printf("\nGidilen Yol: ");
                char path[MAX_CITIES];
                int pathIndex = 0;
                int current = i;
                
                while (current != -1) {
                    path[pathIndex++] = (char)(current + 65);
                    current = previous[current];
                }
                path[pathIndex] = '\0';
                
                reverseString(path);
                printPath(path, cityData);
            }
            printf("\n");
        }
    }
    
    free(distance);
    free(previous);
    free(visited);
}

// Şehir verilerini yükleme
static int loadCityData(CityData *cityData, const char *filename) {
    FILE *file = fopen(filename, "r");
    if (!file) {
        printf("Şehir kodları dosyası bulunamadı: %s\n", filename);
        return -1;
    }
    
    char buffer[255];
    int maxCode = 0;
    
    // İlk geçiş: maksimum kodu bul
    while (fscanf(file, "%254s", buffer) == 1) {
        strtok(buffer, "-");
        char *codeStr = strtok(NULL, "-");
        if (codeStr) {
            int code = atoi(codeStr);
            if (code > maxCode) maxCode = code;
        }
    }
    
    // Yol dizisi MAX_CITIES elemanlı: son eleman '\0' için ayrılır
    if (maxCode < 1 || maxCode >= MAX_CITIES) {
        printf("Şehir kodları 1-%d arasında olmalı: %s\n", MAX_CITIES - 1, filename);
        fclose(file);
        return -1;
    }
    
    cityData->cityCount = maxCode;
    cityData->cityNames = (char**)calloc(maxCode + 1, sizeof(char*));
    
    if (!cityData->cityNames) {
        printf("Bellek hatası!\n");
        fclose(file);
        return -1;
    }
    
    for (int i = 0; i <= maxCode; i++) {
        cityData->cityNames[i] = (char*)calloc(MAX_CITY_NAME_LEN, sizeof(char));
        if (!cityData->cityNames[i]) {
            printf("Bellek hatası!\n");
            fclose(file);
            return -1;
        }
    }
    
    rewind(file);
    
    // İkinci geçiş: verileri yükle
    while (fscanf(file, "%254s", buffer) == 1) {
        char *cityName = strtok(buffer, "-");
        char *codeStr = strtok(NULL, "-");
        if (codeStr) {
            int code = atoi(codeStr);
            if (code >= 1 && code <= maxCode) {
                snprintf(cityData->cityNames[code], MAX_CITY_NAME_LEN, "%s", cityName);
            }
        }
    }
    
    fclose(file);
    return 1;
}

// Mesafe verilerini yükleme
static int loadDistances(Graph *graph, const CityData *cityData, const char *filename) {
    FILE *file = fopen(filename, "r");
    if (!file) {
        printf("Şehir mesafe dosyası bulunamadı: %s\n", filename);
        return -1;
    }
    
    int n = cityData->cityCount + 1;
    graph->cityCount = cityData->cityCount;
    graph->adjacencyMatrix = (int**)calloc(n, sizeof(int*));
    
    if (!graph->adjacencyMatrix) {
        printf("Bellek hatası!\n");
        fclose(file);
        return -1;
    }
    
    for (int i = 0; i < n; i++) {
        graph->adjacencyMatrix[i] = (int*)malloc(n * sizeof(int));
        if (!graph->adjacencyMatrix[i]) {
            printf("Bellek hatası!\n");
            fclose(file);
            return -1;
        }
        
        for (int j = 0; j < n; j++) {
            graph->adjacencyMatrix[i][j] = INF;
        }
    }
    
    char buffer[255];
    while (fscanf(file, "%254s", buffer) == 1) {
        char *city1 = strtok(buffer, "-");
        char *city2 = strtok(NULL, "-");
        char *distanceStr = strtok(NULL, "-");
        
        if (city1 && city2 && distanceStr) {
            int code1 = findCityCode(city1, cityData);
            int code2 = findCityCode(city2, cityData);
            int distance = atoi(distanceStr);
            
            if (code1 > 0 && code2 > 0 && distance >= 0) {
                graph->adjacencyMatrix[code1][code2] = distance;
                graph->adjacencyMatrix[code2][code1] = distance;
            }
        }
    }
    
    fclose(file);
    return 1;
}

// Bellek temizleme fonksiyonları
static void freeCityData(CityData *cityData) {
    if (cityData->cityNames) {
        for (int i = 0; i <= cityData->cityCount; i++) {
            free(cityData->cityNames[i]);
        }
        free(cityData->cityNames);
    }
}

static void freeGraph(Graph *graph) {
    if (graph->adjacencyMatrix) {
        for (int i = 0; i <= graph->cityCount; i++) {
            free(graph->adjacencyMatrix[i]);
        }
        free(graph->adjacencyMatrix);
    }
}

// Geçerli şehir kodu alma
static int getValidCityCode(const CityData *cityData, const char *prompt) {
    int code = 0;
    do {
        printf("%s (1-%d): ", prompt, cityData->cityCount);
        if (scanf("%d", &code) != 1) {
            printf("Geçersiz giriş! Lütfen bir sayı girin.\n");
            clearInput();
            code = 0;
            continue;
        }
        if (code < 1 || code > cityData->cityCount) {
            printf("Lütfen geçerli bir şehir kodu girin (1-%d)!\n", cityData->cityCount);
        }
    } while (code < 1 || code > cityData->cityCount);
    return code;
}

// Menü yazdırma
static void printMenu(void) {
    printf("\n=== DİJKSTRA ALGORİTMASI - EN KISA YOL ===\n");
    printf("1. İki şehir arası en kısa yol\n");
    printf("2. Merkez şehirden tüm şehirlere en kısa yollar\n");
    printf("3. Çıkış\n");
    printf("Seçiminiz: ");
}

// Girdi bufferını temizle; girdi bittiyse (EOF) sonsuz döngüye girmeden çık
static void clearInput(void) {
    int c;
    while ((c = getchar()) != '\n') {
        if (c == EOF) exit(0);
    }
}

// Kullanıcı seçimi alma
static int getUserChoice(void) {
    int choice;
    if (scanf("%d", &choice) != 1) {
        clearInput();
        return -1;
    }
    return choice;
}

// Ana fonksiyon
int main(void) {
    console_utf8_init();

    CityData cityData = {0};
    Graph graph = {0};
    
    printf("Dijkstra Algoritması - Şehirler Arası En Kısa Yol\n");
    printf("================================================\n");
    
    // Veri dosyalarını yükle
    if (loadCityData(&cityData, "sehir kod.txt") == -1) {
        freeCityData(&cityData);
        pause_if_own_console();
        return -1;
    }
    
    if (loadDistances(&graph, &cityData, "sehir mesafe.txt") == -1) {
        freeCityData(&cityData);
        freeGraph(&graph);
        pause_if_own_console();
        return -1;
    }
    
    printf("Toplam %d şehir yüklendi.\n", cityData.cityCount);
    
    // Ana döngü
    while (1) {
        printMenu();
        int choice = getUserChoice();
        
        switch (choice) {
            case 1: {
                int source = getValidCityCode(&cityData, "Kaynak şehir kodunu girin");
                int target = getValidCityCode(&cityData, "Hedef şehir kodunu girin");
                
                printf("\nEn kısa yol: ");
                int distance = dijkstra(&graph, source, target, &cityData);
                printf("\nEn kısa mesafe: %d\n", distance == INF ? -1 : distance);
                break;
            }
            case 2: {
                int source = getValidCityCode(&cityData, "Merkez şehir kodunu girin");
                dijkstraAll(&graph, source, &cityData);
                break;
            }
            case 3:
                printf("Program sonlandırılıyor...\n");
                freeCityData(&cityData);
                freeGraph(&graph);
                return 0;
            default:
                printf("Geçersiz seçim! Lütfen 1-3 arası bir sayı girin.\n");
                break;
        }
    }
    
    return 0;
}