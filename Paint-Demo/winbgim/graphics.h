#ifndef GRAPHICS_H
#define GRAPHICS_H

#include <windows.h>
#include <iostream>
#include <cmath>

// Color constants
#define BLACK 0
#define BLUE 1
#define GREEN 2
#define CYAN 3
#define RED 4
#define MAGENTA 5
#define BROWN 6
#define LIGHTGRAY 7
#define DARKGRAY 8
#define LIGHTBLUE 9
#define LIGHTGREEN 10
#define LIGHTCYAN 11
#define LIGHTRED 12
#define LIGHTMAGENTA 13
#define YELLOW 14
#define WHITE 15

// Mouse constants
#define WM_LBUTTONDOWN 0x0201
#define WM_LBUTTONUP 0x0202
#define WM_RBUTTONDOWN 0x0204
#define WM_RBUTTONUP 0x0205

// Graphics functions
void initwindow(int width, int height, const char* title = "Graphics Window");
void closegraph();
void cleardevice();
void setcolor(int color);
void setfillstyle(int pattern, int color);
void floodfill(int x, int y, int border);
void outtextxy(int x, int y, const char* text);
void moveto(int x, int y);
void lineto(int x, int y);
void line(int x1, int y1, int x2, int y2);
void rectangle(int left, int top, int right, int bottom);
void circle(int x, int y, int radius);
void ellipse(int x, int y, int stangle, int endangle, int xradius, int yradius);
void arc(int x, int y, int stangle, int endangle, int radius);
void pieslice(int x, int y, int stangle, int endangle, int radius);
void bar(int left, int top, int right, int bottom);
void bar3d(int left, int top, int right, int bottom, int depth, int topflag);
void drawpoly(int numpoints, int* points);
void fillpoly(int numpoints, int* points);
void putpixel(int x, int y, int color);
int getpixel(int x, int y);
void setlinestyle(int linestyle, unsigned int pattern, int thickness);
void settextstyle(int font, int direction, int charsize);
void setbkcolor(int color);
int getbkcolor();
int getcolor();
void getimage(int left, int top, int right, int bottom, void* bitmap);
void putimage(int left, int top, void* bitmap, int op);
void imagesize(int left, int top, int right, int bottom);
void readimagefile(const char* filename, int left, int top, int right, int bottom);
void writeimagefile(const char* filename, int left, int top, int right, int bottom);
void Sleep(int milliseconds);

// Mouse functions
void initmouse();
void getmousepos(int* x, int* y);
int mousex();
int mousey();
int ismouseclick(int kind);
void clearmouseclick(int kind);
void registermousehandler(int kind, void (*handler)(int, int));

// Text functions
void settextjustify(int horiz, int vert);
void setusercharsize(int multx, int divx, int multy, int divy);
void outtext(const char* text);
void outtextxy(int x, int y, const char* text);

// Utility functions
int getmaxx();
int getmaxy();
int getx();
int gety();
void delay(int milliseconds);

// Line styles
#define SOLID_LINE 0
#define DOTTED_LINE 1
#define CENTER_LINE 2
#define DASHED_LINE 3
#define USERBIT_LINE 4

// Fill patterns
#define EMPTY_FILL 0
#define SOLID_FILL 1
#define LINE_FILL 2
#define LTSLASH_FILL 3
#define SLASH_FILL 4
#define BKSLASH_FILL 5
#define LTBKSLASH_FILL 6
#define HATCH_FILL 7
#define XHATCH_FILL 8
#define INTERLEAVE_FILL 9
#define WIDE_DOT_FILL 10
#define CLOSE_DOT_FILL 11
#define USER_FILL 12

// Text justification
#define LEFT_TEXT 0
#define CENTER_TEXT 1
#define RIGHT_TEXT 2
#define BOTTOM_TEXT 0
#define TOP_TEXT 2

// Fonts
#define DEFAULT_FONT 0
#define TRIPLEX_FONT 1
#define SMALL_FONT 2
#define SANS_SERIF_FONT 3
#define GOTHIC_FONT 4

// Directions
#define HORIZ_DIR 0
#define VERT_DIR 1

// Putimage operations
#define COPY_PUT 0
#define XOR_PUT 1
#define OR_PUT 2
#define AND_PUT 3
#define NOT_PUT 4

#endif // GRAPHICS_H
