QT += core gui widgets

CONFIG += c++17

SOURCES += \
    gui_main.cpp \
    lz77core.cpp \
    mainwindow.cpp \
    dialoghakkinda.cpp

HEADERS += \
    lz77core.h \
    mainwindow.h \
    dialoghakkinda.h

FORMS += \
    mainwindow.ui \
    dialoghakkinda.ui

# Windows: UTF-8 kaynak dosyaları
msvc:QMAKE_CXXFLAGS += /utf-8

TARGET = lz77_qt
TEMPLATE = app
