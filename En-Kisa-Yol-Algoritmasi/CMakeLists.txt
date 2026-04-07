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
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} /W4")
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

# SFML bulma (opsiyonel)
find_package(SFML 2.5 COMPONENTS graphics window system QUIET)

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
    
    target_link_libraries(kruskal_visual
        sfml-graphics
        sfml-window
        sfml-system
    )
    
    # Windows için SFML DLL'lerini kopyala
    if(WIN32)
        add_custom_command(TARGET kruskal_visual POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
            $<TARGET_FILE:sfml-graphics>
            $<TARGET_FILE:sfml-window>
            $<TARGET_FILE:sfml-system>
            $<TARGET_FILE_DIR:kruskal_visual>
        )
    endif()
    
    message(STATUS "SFML bulundu - Görsel uygulama derlenecek")
else()
    message(WARNING "SFML bulunamadı - Sadece temel uygulama derlenecek")
    message(STATUS "SFML kurulumu için: https://www.sfml-dev.org/download.php")
endif()

# Test uygulaması
add_executable(kruskal_test
    test_kruskal.cpp
)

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
