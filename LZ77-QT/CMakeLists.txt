cmake_minimum_required(VERSION 3.16)
project(LZ77Compressor LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)

if(MSVC)
    add_compile_options(/W4 /utf-8)
else()
    add_compile_options(-Wall -Wextra)
endif()

find_package(QT NAMES Qt6 Qt5 REQUIRED COMPONENTS Widgets)
find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS Widgets)

add_executable(lz77_qt WIN32
    gui_main.cpp
    lz77core.cpp
    lz77core.h
    mainwindow.cpp
    mainwindow.h
    mainwindow.ui
    dialoghakkinda.cpp
    dialoghakkinda.h
    dialoghakkinda.ui
)

target_link_libraries(lz77_qt PRIVATE Qt${QT_VERSION_MAJOR}::Widgets)

if(WIN32 AND MSVC)
    set_target_properties(lz77_qt PROPERTIES WIN32_EXECUTABLE TRUE)
endif()

install(TARGETS lz77_qt RUNTIME DESTINATION bin)
