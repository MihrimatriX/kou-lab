#include "graphics.h"
#include <iostream>
#include <cmath>
#include <vector>
#include <string>

// Global variables
static HWND hwnd = nullptr;
static HDC hdc = nullptr;
static HDC memdc = nullptr;
static HBITMAP hbitmap = nullptr;
static int window_width = 800;
static int window_height = 600;
static int current_color = WHITE;
static int current_fill_pattern = SOLID_FILL;
static int current_fill_color = WHITE;
static int current_line_style = SOLID_LINE;
static int current_line_thickness = 1;
static int current_bk_color = BLACK;
static int current_x = 0;
static int current_y = 0;

// Mouse state
static int mouse_x = 0;
static int mouse_y = 0;
static bool mouse_clicked = false;
static int mouse_click_type = 0;

// Window procedure
LRESULT CALLBACK WindowProc(HWND hwnd, UINT uMsg, WPARAM wParam, LPARAM lParam) {
    switch (uMsg) {
        case WM_PAINT: {
            PAINTSTRUCT ps;
            HDC hdc = BeginPaint(hwnd, &ps);
            BitBlt(hdc, 0, 0, window_width, window_height, memdc, 0, 0, SRCCOPY);
            EndPaint(hwnd, &ps);
            return 0;
        }
        case WM_LBUTTONDOWN:
            mouse_x = LOWORD(lParam);
            mouse_y = HIWORD(lParam);
            mouse_clicked = true;
            mouse_click_type = WM_LBUTTONDOWN;
            return 0;
        case WM_LBUTTONUP:
            mouse_x = LOWORD(lParam);
            mouse_y = HIWORD(lParam);
            mouse_clicked = true;
            mouse_click_type = WM_LBUTTONUP;
            return 0;
        case WM_RBUTTONDOWN:
            mouse_x = LOWORD(lParam);
            mouse_y = HIWORD(lParam);
            mouse_clicked = true;
            mouse_click_type = WM_RBUTTONDOWN;
            return 0;
        case WM_RBUTTONUP:
            mouse_x = LOWORD(lParam);
            mouse_y = HIWORD(lParam);
            mouse_clicked = true;
            mouse_click_type = WM_RBUTTONUP;
            return 0;
        case WM_DESTROY:
            PostQuitMessage(0);
            return 0;
    }
    return DefWindowProc(hwnd, uMsg, wParam, lParam);
}

// Color conversion
COLORREF GetColorRef(int color) {
    switch (color) {
        case BLACK: return RGB(0, 0, 0);
        case BLUE: return RGB(0, 0, 255);
        case GREEN: return RGB(0, 255, 0);
        case CYAN: return RGB(0, 255, 255);
        case RED: return RGB(255, 0, 0);
        case MAGENTA: return RGB(255, 0, 255);
        case BROWN: return RGB(165, 42, 42);
        case LIGHTGRAY: return RGB(192, 192, 192);
        case DARKGRAY: return RGB(128, 128, 128);
        case LIGHTBLUE: return RGB(173, 216, 230);
        case LIGHTGREEN: return RGB(144, 238, 144);
        case LIGHTCYAN: return RGB(224, 255, 255);
        case LIGHTRED: return RGB(255, 182, 193);
        case LIGHTMAGENTA: return RGB(255, 192, 203);
        case YELLOW: return RGB(255, 255, 0);
        case WHITE: return RGB(255, 255, 255);
        default: return RGB(255, 255, 255);
    }
}

void initwindow(int width, int height, const char* title) {
    window_width = width;
    window_height = height;
    
    WNDCLASS wc = {};
    wc.lpfnWndProc = WindowProc;
    wc.hInstance = GetModuleHandle(nullptr);
    wc.lpszClassName = "GraphicsWindow";
    wc.hbrBackground = (HBRUSH)(COLOR_WINDOW + 1);
    wc.hCursor = LoadCursor(nullptr, IDC_ARROW);
    
    RegisterClass(&wc);
    
    hwnd = CreateWindowEx(
        0,
        "GraphicsWindow",
        title,
        WS_OVERLAPPEDWINDOW,
        CW_USEDEFAULT, CW_USEDEFAULT,
        width, height,
        nullptr, nullptr,
        GetModuleHandle(nullptr),
        nullptr
    );
    
    if (hwnd) {
        hdc = GetDC(hwnd);
        memdc = CreateCompatibleDC(hdc);
        hbitmap = CreateCompatibleBitmap(hdc, width, height);
        SelectObject(memdc, hbitmap);
        
        // Fill with background color
        HBRUSH brush = CreateSolidBrush(GetColorRef(current_bk_color));
        RECT rect = {0, 0, width, height};
        FillRect(memdc, &rect, brush);
        DeleteObject(brush);
        
        ShowWindow(hwnd, SW_SHOW);
        UpdateWindow(hwnd);
    }
}

void closegraph() {
    if (hbitmap) DeleteObject(hbitmap);
    if (memdc) DeleteDC(memdc);
    if (hdc) ReleaseDC(hwnd, hdc);
    if (hwnd) DestroyWindow(hwnd);
}

void cleardevice() {
    if (memdc) {
        HBRUSH brush = CreateSolidBrush(GetColorRef(current_bk_color));
        RECT rect = {0, 0, window_width, window_height};
        FillRect(memdc, &rect, brush);
        DeleteObject(brush);
    }
}

void setcolor(int color) {
    current_color = color;
}

void setfillstyle(int pattern, int color) {
    current_fill_pattern = pattern;
    current_fill_color = color;
}

void floodfill(int x, int y, int border) {
    // Simple flood fill implementation
    HBRUSH brush = CreateSolidBrush(GetColorRef(current_fill_color));
    HBRUSH old_brush = (HBRUSH)SelectObject(memdc, brush);
    ExtFloodFill(memdc, x, y, GetColorRef(border), FLOODFILLSURFACE);
    SelectObject(memdc, old_brush);
    DeleteObject(brush);
}

void outtextxy(int x, int y, const char* text) {
    if (memdc) {
        SetTextColor(memdc, GetColorRef(current_color));
        SetBkMode(memdc, TRANSPARENT);
        TextOut(memdc, x, y, text, strlen(text));
    }
}

void moveto(int x, int y) {
    current_x = x;
    current_y = y;
}

void lineto(int x, int y) {
    if (memdc) {
        HPEN pen = CreatePen(current_line_style, current_line_thickness, GetColorRef(current_color));
        HPEN old_pen = (HPEN)SelectObject(memdc, pen);
        MoveToEx(memdc, current_x, current_y, nullptr);
        LineTo(memdc, x, y);
        SelectObject(memdc, old_pen);
        DeleteObject(pen);
    }
    current_x = x;
    current_y = y;
}

void line(int x1, int y1, int x2, int y2) {
    if (memdc) {
        HPEN pen = CreatePen(current_line_style, current_line_thickness, GetColorRef(current_color));
        HPEN old_pen = (HPEN)SelectObject(memdc, pen);
        MoveToEx(memdc, x1, y1, nullptr);
        LineTo(memdc, x2, y2);
        SelectObject(memdc, old_pen);
        DeleteObject(pen);
    }
}

void rectangle(int left, int top, int right, int bottom) {
    if (memdc) {
        HPEN pen = CreatePen(current_line_style, current_line_thickness, GetColorRef(current_color));
        HPEN old_pen = (HPEN)SelectObject(memdc, pen);
        HBRUSH brush = CreateSolidBrush(GetColorRef(current_fill_color));
        HBRUSH old_brush = (HBRUSH)SelectObject(memdc, brush);
        Rectangle(memdc, left, top, right, bottom);
        SelectObject(memdc, old_pen);
        SelectObject(memdc, old_brush);
        DeleteObject(pen);
        DeleteObject(brush);
    }
}

void circle(int x, int y, int radius) {
    if (memdc) {
        HPEN pen = CreatePen(current_line_style, current_line_thickness, GetColorRef(current_color));
        HPEN old_pen = (HPEN)SelectObject(memdc, pen);
        HBRUSH brush = CreateSolidBrush(GetColorRef(current_fill_color));
        HBRUSH old_brush = (HBRUSH)SelectObject(memdc, brush);
        Ellipse(memdc, x - radius, y - radius, x + radius, y + radius);
        SelectObject(memdc, old_pen);
        SelectObject(memdc, old_brush);
        DeleteObject(pen);
        DeleteObject(brush);
    }
}

void ellipse(int x, int y, int stangle, int endangle, int xradius, int yradius) {
    if (memdc) {
        HPEN pen = CreatePen(current_line_style, current_line_thickness, GetColorRef(current_color));
        HPEN old_pen = (HPEN)SelectObject(memdc, pen);
        HBRUSH brush = CreateSolidBrush(GetColorRef(current_fill_color));
        HBRUSH old_brush = (HBRUSH)SelectObject(memdc, brush);
        Ellipse(memdc, x - xradius, y - yradius, x + xradius, y + yradius);
        SelectObject(memdc, old_pen);
        SelectObject(memdc, old_brush);
        DeleteObject(pen);
        DeleteObject(brush);
    }
}

void arc(int x, int y, int stangle, int endangle, int radius) {
    if (memdc) {
        HPEN pen = CreatePen(current_line_style, current_line_thickness, GetColorRef(current_color));
        HPEN old_pen = (HPEN)SelectObject(memdc, pen);
        Arc(memdc, x - radius, y - radius, x + radius, y + radius,
            x + radius * cos(stangle * M_PI / 180), y - radius * sin(stangle * M_PI / 180),
            x + radius * cos(endangle * M_PI / 180), y - radius * sin(endangle * M_PI / 180));
        SelectObject(memdc, old_pen);
        DeleteObject(pen);
    }
}

void pieslice(int x, int y, int stangle, int endangle, int radius) {
    if (memdc) {
        HPEN pen = CreatePen(current_line_style, current_line_thickness, GetColorRef(current_color));
        HPEN old_pen = (HPEN)SelectObject(memdc, pen);
        HBRUSH brush = CreateSolidBrush(GetColorRef(current_fill_color));
        HBRUSH old_brush = (HBRUSH)SelectObject(memdc, brush);
        Pie(memdc, x - radius, y - radius, x + radius, y + radius,
            x + radius * cos(stangle * M_PI / 180), y - radius * sin(stangle * M_PI / 180),
            x + radius * cos(endangle * M_PI / 180), y - radius * sin(endangle * M_PI / 180));
        SelectObject(memdc, old_pen);
        SelectObject(memdc, old_brush);
        DeleteObject(pen);
        DeleteObject(brush);
    }
}

void bar(int left, int top, int right, int bottom) {
    if (memdc) {
        HBRUSH brush = CreateSolidBrush(GetColorRef(current_fill_color));
        HBRUSH old_brush = (HBRUSH)SelectObject(memdc, brush);
        Rectangle(memdc, left, top, right, bottom);
        SelectObject(memdc, old_brush);
        DeleteObject(brush);
    }
}

void bar3d(int left, int top, int right, int bottom, int depth, int topflag) {
    bar(left, top, right, bottom);
    // Simple 3D effect
    if (memdc) {
        HPEN pen = CreatePen(PS_SOLID, 1, GetColorRef(DARKGRAY));
        HPEN old_pen = (HPEN)SelectObject(memdc, pen);
        MoveToEx(memdc, right, top, nullptr);
        LineTo(memdc, right + depth, top - depth);
        LineTo(memdc, right + depth, bottom - depth);
        LineTo(memdc, right, bottom);
        SelectObject(memdc, old_pen);
        DeleteObject(pen);
    }
}

void drawpoly(int numpoints, int* points) {
    if (memdc && numpoints > 0) {
        HPEN pen = CreatePen(current_line_style, current_line_thickness, GetColorRef(current_color));
        HPEN old_pen = (HPEN)SelectObject(memdc, pen);
        POINT* pts = new POINT[numpoints];
        for (int i = 0; i < numpoints; i++) {
            pts[i].x = points[i * 2];
            pts[i].y = points[i * 2 + 1];
        }
        Polyline(memdc, pts, numpoints);
        delete[] pts;
        SelectObject(memdc, old_pen);
        DeleteObject(pen);
    }
}

void fillpoly(int numpoints, int* points) {
    if (memdc && numpoints > 0) {
        HPEN pen = CreatePen(current_line_style, current_line_thickness, GetColorRef(current_color));
        HPEN old_pen = (HPEN)SelectObject(memdc, pen);
        HBRUSH brush = CreateSolidBrush(GetColorRef(current_fill_color));
        HBRUSH old_brush = (HBRUSH)SelectObject(memdc, brush);
        POINT* pts = new POINT[numpoints];
        for (int i = 0; i < numpoints; i++) {
            pts[i].x = points[i * 2];
            pts[i].y = points[i * 2 + 1];
        }
        Polygon(memdc, pts, numpoints);
        delete[] pts;
        SelectObject(memdc, old_pen);
        SelectObject(memdc, old_brush);
        DeleteObject(pen);
        DeleteObject(brush);
    }
}

void putpixel(int x, int y, int color) {
    if (memdc) {
        SetPixel(memdc, x, y, GetColorRef(color));
    }
}

int getpixel(int x, int y) {
    if (memdc) {
        COLORREF color = GetPixel(memdc, x, y);
        // Convert back to our color constants (simplified)
        if (color == RGB(0, 0, 0)) return BLACK;
        if (color == RGB(255, 255, 255)) return WHITE;
        return WHITE; // Default
    }
    return BLACK;
}

void setlinestyle(int linestyle, unsigned int pattern, int thickness) {
    current_line_style = linestyle;
    current_line_thickness = thickness;
}

void settextstyle(int font, int direction, int charsize) {
    // Simplified text style setting
}

void setbkcolor(int color) {
    current_bk_color = color;
}

int getbkcolor() {
    return current_bk_color;
}

int getcolor() {
    return current_color;
}

void getimage(int left, int top, int right, int bottom, void* bitmap) {
    // Simplified image capture
}

void putimage(int left, int top, void* bitmap, int op) {
    // Simplified image display
}

void imagesize(int left, int top, int right, int bottom) {
    // Return image size
}

void readimagefile(const char* filename, int left, int top, int right, int bottom) {
    // Load BMP file and display
    HBITMAP hbm = (HBITMAP)LoadImage(nullptr, filename, IMAGE_BITMAP, 
                                    right - left, bottom - top, LR_LOADFROMFILE);
    if (hbm) {
        HDC tempdc = CreateCompatibleDC(memdc);
        HBITMAP old_bmp = (HBITMAP)SelectObject(tempdc, hbm);
        BitBlt(memdc, left, top, right - left, bottom - top, tempdc, 0, 0, SRCCOPY);
        SelectObject(tempdc, old_bmp);
        DeleteDC(tempdc);
        DeleteObject(hbm);
    }
}

void writeimagefile(const char* filename, int left, int top, int right, int bottom) {
    // Save current graphics to file
}

void Sleep(int milliseconds) {
    ::Sleep(milliseconds);
}

// Mouse functions
void initmouse() {
    // Mouse is automatically initialized with the window
}

void getmousepos(int* x, int* y) {
    *x = mouse_x;
    *y = mouse_y;
}

int mousex() {
    return mouse_x;
}

int mousey() {
    return mouse_y;
}

int ismouseclick(int kind) {
    if (mouse_clicked && mouse_click_type == kind) {
        return 1;
    }
    return 0;
}

void clearmouseclick(int kind) {
    if (mouse_clicked && mouse_click_type == kind) {
        mouse_clicked = false;
    }
}

void registermousehandler(int kind, void (*handler)(int, int)) {
    // Mouse handler registration (simplified)
}

// Text functions
void settextjustify(int horiz, int vert) {
    // Text justification setting
}

void setusercharsize(int multx, int divx, int multy, int divy) {
    // Character size setting
}

void outtext(const char* text) {
    outtextxy(current_x, current_y, text);
}

// Utility functions
int getmaxx() {
    return window_width - 1;
}

int getmaxy() {
    return window_height - 1;
}

int getx() {
    return current_x;
}

int gety() {
    return current_y;
}

void delay(int milliseconds) {
    Sleep(milliseconds);
}
