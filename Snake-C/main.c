#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <windows.h>
#include <conio.h>

// Sabitler
#define BOARD_SIZE 30
#define INITIAL_LENGTH 3
#define INITIAL_ROW 9
#define INITIAL_COL 7
#define SCORE_MULTIPLIER 5
#define GAME_SPEED 100  // milisaniye
#define EMPTY 0
#define WALL 1
#define SNAKE_BODY 10
#define SNAKE_HEAD 11
#define FOOD 100

// Yön enum'ı
enum Direction {
    UP = 1,
    RIGHT = 2,
    DOWN = 3,
    LEFT = 4
};

// Yılan yapısı
typedef struct Snake {
    int row;
    int col;
    struct Snake *next;
} Snake;

/**
 * Yılanı belirtilen yönde ilerletir
 * @param tail Yılanın kuyruk pointer'ı
 * @param direction Hareket yönü
 * @param length Yılanın boyu (pointer)
 * @param hasFood Yem var mı kontrolü (1: var, 0: yok)
 * @param headPos Başın koordinatlarını tutan dizi
 * @return Yeni kuyruk pointer'ı
 */
static Snake* moveSnake(Snake *tail, int direction, int *length, int hasFood, int headPos[2]) {
    int i;
    Snake *temp = tail;
    int deltaRow = 0, deltaCol = 0;
    
    // Yön belirleme
    switch(direction) {
        case UP:    deltaRow = -1; deltaCol = 0; break;
        case RIGHT: deltaRow = 0;  deltaCol = 1; break;
        case DOWN:  deltaRow = 1;  deltaCol = 0; break;
        case LEFT:  deltaRow = 0;  deltaCol = -1; break;
        default: return temp;
    }
    
    // Yem yediyse yeni segment ekle
    if (!hasFood) {
        temp = (Snake*)malloc(sizeof(Snake));
        if (temp == NULL) {
            printf("Bellek hatasi!\n");
            exit(1);
        }
        temp->next = tail;
        temp->row = tail->row;
        temp->col = tail->col;
        (*length)++;
        tail = temp;  // kaydırma yeni kuyruktan başlamalı, yoksa liste sonu aşılır
    }
    
    // Tüm segmentleri kaydır
    for(i = 0; i < *length - 1; i++) {
        tail->row = tail->next->row;
        tail->col = tail->next->col;
        tail = tail->next;
    }
    
    // Başı yeni konuma taşı
    tail->row += deltaRow;
    tail->col += deltaCol;
    headPos[0] = tail->row;
    headPos[1] = tail->col;
    
    return temp;
}

/**
 * Oyun tahtasına rastgele yem yerleştirir
 * @param board Oyun tahtası
 */
static void placeFood(int board[BOARD_SIZE][BOARD_SIZE]) {
    int food, row, col;
    do {
        food = rand() % (BOARD_SIZE * BOARD_SIZE);
        col = (food % BOARD_SIZE);
        row = (food / BOARD_SIZE);
    } while(board[row][col] != EMPTY);
    board[row][col] = FOOD;
}

/**
 * Yönün geçerli olup olmadığını kontrol eder (ters yöne gitmeyi engeller)
 * @param newDir Yeni yön
 * @param oldDir Eski yön
 * @return Geçerli yön
 */
static char validateDirection(char newDir, char oldDir) {
    // Ters yön kontrolleri
    if ((newDir == 'w' || newDir == 'W') && (oldDir == 's' || oldDir == 'S'))
        return oldDir;
    if ((newDir == 's' || newDir == 'S') && (oldDir == 'w' || oldDir == 'W'))
        return oldDir;
    if ((newDir == 'a' || newDir == 'A') && (oldDir == 'd' || oldDir == 'D'))
        return oldDir;
    if ((newDir == 'd' || newDir == 'D') && (oldDir == 'a' || oldDir == 'A'))
        return oldDir;
    return newDir;
}

/**
 * Karakteri yön enum değerine çevirir
 * @param dir Yön karakteri
 * @return Yön enum değeri, geçersizse -1
 */
static int charToDirection(char dir) {
    if (dir == 'w' || dir == 'W') return UP;
    if (dir == 'd' || dir == 'D') return RIGHT;
    if (dir == 's' || dir == 'S') return DOWN;
    if (dir == 'a' || dir == 'A') return LEFT;
    return -1;
}

/**
 * Oyun tahtasını ekrana yazdırır
 * @param tail Yılanın kuyruk pointer'ı
 * @param tailBackup Kuyruk pointer'ının yedeği
 * @param board Oyun tahtası
 * @param length Yılanın boyu
 * @param headPos Başın koordinatları
 * @param gameOver Oyun bitiş flag'i (pointer)
 * @param score Skor
 */
static void printBoard(Snake *tail, Snake *tailBackup, int board[BOARD_SIZE][BOARD_SIZE], 
                int length, int headPos[2], int *gameOver, int score) {
    int i, j;
    Snake *current = tail;
    
    // Yılanı tahtaya yerleştir
    for(i = 0; i < length - 1; i++) {
        if (current == NULL) break;
        
        // Çarpışma kontrolü (baş ile beden)
        if(current->row == headPos[0] && current->col == headPos[1]) {
            *gameOver = 1;
        }
        
        board[current->row][current->col] = SNAKE_BODY;
        current = current->next;
    }
    
    if (current != NULL) {
        board[current->row][current->col] = SNAKE_HEAD;
    }
    
    // Duvara çarpışma kontrolü
    if(headPos[0] == 0 || headPos[0] == BOARD_SIZE - 1 || 
       headPos[1] == 0 || headPos[1] == BOARD_SIZE - 1) {
        *gameOver = 1;
    }
    
    // Tahtayı ekrana yazdır
    for(i = 0; i < BOARD_SIZE; i++) {
        for(j = 0; j < BOARD_SIZE; j++) {
            switch(board[i][j]) {
                case WALL:
                    printf("%c%c", 219, 219);
                    break;
                case FOOD:
                    printf("%c ", 254);
                    break;
                case EMPTY:
                    printf("  ");
                    break;
                case SNAKE_BODY:
                    printf("%c%c", 177, 177);
                    break;
                case SNAKE_HEAD:
                    printf("%c%c", 232, 232);
                    break;
                default:
                    printf("  ");
            }
            
            // Skor gösterimi
            if(i == 0 && j == BOARD_SIZE - 1) {
                printf(" SKOR=%d", score * SCORE_MULTIPLIER);
            }
        }
        printf("\n");
    }
    
    // Yılanı tahtadan temizle
    current = tailBackup;
    for(i = 0; i < length; i++) {
        if (current == NULL) break;
        board[current->row][current->col] = EMPTY;
        current = current->next;
    }
}

/**
 * Bellekteki yılanı temizler
 * @param tail Yılanın kuyruk pointer'ı
 */
static void freeSnake(Snake *tail) {
    Snake *current = tail;
    while(current != NULL) {
        Snake *next = current->next;
        free(current);
        current = next;
    }
}

/**
 * Oyun tahtasını başlangıç durumuna getirir
 * @param board Oyun tahtası
 */
static void initBoard(int board[BOARD_SIZE][BOARD_SIZE]) {
    int i, j;
    for(i = 0; i < BOARD_SIZE; i++) {
        for(j = 0; j < BOARD_SIZE; j++) {
            if(i == 0 || j == 0 || i == BOARD_SIZE - 1 || j == BOARD_SIZE - 1) {
                board[i][j] = WALL;
            } else {
                board[i][j] = EMPTY;
            }
        }
    }
}

/**
 * Yılanı başlangıç durumuna getirir
 * @return Yılanın kuyruk pointer'ı
 */
static Snake* initSnake(void) {
    Snake *tail = (Snake*)malloc(sizeof(Snake));
    if (tail == NULL) {
        printf("Bellek hatasi!\n");
        exit(1);
    }
    
    tail->row = INITIAL_ROW;
    tail->col = INITIAL_COL;
    
    tail->next = (Snake*)malloc(sizeof(Snake));
    if (tail->next == NULL) {
        printf("Bellek hatasi!\n");
        free(tail);
        exit(1);
    }
    
    tail->next->row = INITIAL_ROW;
    tail->next->col = INITIAL_COL + 1;
    
    tail->next->next = (Snake*)malloc(sizeof(Snake));
    if (tail->next->next == NULL) {
        printf("Bellek hatasi!\n");
        free(tail->next);
        free(tail);
        exit(1);
    }
    
    tail->next->next->row = INITIAL_ROW;
    tail->next->next->col = INITIAL_COL + 2;
    tail->next->next->next = NULL;
    
    return tail;
}

int main() {
    srand((unsigned int)time(NULL));
    
    // Kutu karakterleri (219, 254, 177) DOS kod sayfasına göre yazılıyor
    SetConsoleOutputCP(857);
    
    int board[BOARD_SIZE][BOARD_SIZE];
    int length = INITIAL_LENGTH;
    int foodCount = 1;
    int gameOver = 0;
    int score = 0;
    char direction = 0;
    char oldDirection = 0;
    int headPos[2] = {INITIAL_ROW, INITIAL_COL + 2};
    
    // Oyun tahtasını başlat
    initBoard(board);
    
    // Yılanı başlat
    Snake *tail = initSnake();
    Snake *tailBackup = tail;
    
    // İlk yemi yerleştir
    placeFood(board);
    
    printf("OYUNA BASLAMAK ICIN HERHANGI BIR TUSA BASIN!!!\n");
    getch();
    
    // Ana oyun döngüsü
    do {
        Sleep(GAME_SPEED);
        
        // Kullanıcı girişini kontrol et
        if(kbhit()) {
            direction = (char)getch();
            // Yılan başta sağa bakar: ilk tuş olarak sola dönüş kendine çarpma olurdu
            direction = validateDirection(direction, oldDirection ? oldDirection : 'd');
        } else {
            direction = oldDirection;
        }
        
        // Geçerli yön kontrolü
        if(direction != 'w' && direction != 'W' && direction != 's' && direction != 'S' &&
           direction != 'a' && direction != 'A' && direction != 'd' && direction != 'D') {
            direction = oldDirection;
        }
        
        // Yılanı hareket ettir
        int dirEnum = charToDirection(direction);
        if(dirEnum != -1) {
            tail = moveSnake(tail, dirEnum, &length, foodCount, headPos);
        }
        
        oldDirection = direction;
        tailBackup = tail;
        
        // Ekranı temizle ve yazdır
        system("CLS");
        printBoard(tail, tailBackup, board, length, headPos, &gameOver, score);
        
        // Yem kontrolü
        foodCount = 0;
        for(int i = 0; i < BOARD_SIZE; i++) {
            for(int j = 0; j < BOARD_SIZE; j++) {
                if(board[i][j] == FOOD) {
                    foodCount++;
                }
            }
        }
        
        // Yem yoksa yeni yem yerleştir
        if(foodCount == 0) {
            score++;
            placeFood(board);
        }
        
    } while(!gameOver);
    
    // Belleği temizle
    freeSnake(tail);
    
    // Oyun bitiş mesajı
    printf("\nOYUN BITTI!!!   SKOR: %d\n", score * SCORE_MULTIPLIER);
    printf("\nCikis icin herhangi bir tusa basin...\n");
    getch();
    
    return 0;
}
