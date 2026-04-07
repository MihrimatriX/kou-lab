cmake_minimum_required(VERSION 3.14)
project(yuv_rgb_cli LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(yuv_rgb_cli
	main.cpp
	YuvToRgbCore.cpp
)

if(MSVC)
	target_compile_options(yuv_rgb_cli PRIVATE /W4 /utf-8)
else()
	target_compile_options(yuv_rgb_cli PRIVATE -Wall -Wextra)
endif()
