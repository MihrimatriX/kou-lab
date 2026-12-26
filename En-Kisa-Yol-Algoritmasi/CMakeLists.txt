cmake_minimum_required(VERSION 3.16)
project(KruskalAlgorithm VERSION 1.0.0 LANGUAGES CXX)

if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

# C++ standardını ayarla
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Compiler flags
if(MSVC)
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} /W4 /utf-8 /EHsc")
else()
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Wall -Wextra -Wpedantic")
endif()

# Debug/Release flags
set(CMAKE_CXX_FLAGS_DEBUG "-g -O0")
set(CMAKE_CXX_FLAGS_RELEASE "-O3 -DNDEBUG")
if(NOT MSVC)
  set(CMAKE_EXE_LINKER_FLAGS_RELEASE "${CMAKE_EXE_LINKER_FLAGS_RELEASE} -s")
endif()

# Include directories
include_directories(${CMAKE_CURRENT_SOURCE_DIR})

# SFML bulma (opsiyonel, statik bağlanır: exe yanında DLL gerekmez)
set(SFML_STATIC_LIBRARIES TRUE)
find_package(SFML 3 COMPONENTS Graphics Window System QUIET)

# Temel kruskal uygulaması (SFML olmadan)
add_executable(kruskal_basic
    modern_kruskal.cpp
)

# Basit görsel kruskal uygulaması (SFML olmadan)
add_executable(kruskal_simple_visual
    simple_visual_kruskal.cpp
)

# Görsel kruskal uygulaması (SFML ile)
if(SFML_FOUND)
    add_executable(kruskal_visual
        visual_kruskal.cpp
    )
    
    target_link_libraries(kruskal_visual PRIVATE
        SFML::Graphics
        SFML::Window
        SFML::System
    )
    
    message(STATUS "SFML bulundu - Görsel uygulama derlenecek")
else()
    message(WARNING "SFML bulunamadı - Sadece temel uygulama derlenecek")
    message(STATUS "SFML kurulumu için: https://www.sfml-dev.org/download.php")
endif()

# Test uygulaması
add_executable(kruskal_test
    test_kruskal.cpp
)
# assert() Release derlemede de çalışsın, yoksa testler hiçbir şeyi denetlemez
if(MSVC)
    target_compile_options(kruskal_test PRIVATE /UNDEBUG)
else()
    target_compile_options(kruskal_test PRIVATE -UNDEBUG)
endif()

# Install targets
install(TARGETS kruskal_basic kruskal_simple_visual
    RUNTIME DESTINATION bin
)

if(SFML_FOUND)
    install(TARGETS kruskal_visual
        RUNTIME DESTINATION bin
    )
endif()

# Package configuration
include(CPack)
