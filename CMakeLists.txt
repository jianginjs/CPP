cmake_minimum_required(VERSION 3.24)

project(cpp_workspace LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

find_package(OpenCV REQUIRED)

add_library(project_warnings INTERFACE)
target_compile_options(
    project_warnings
    INTERFACE
        $<$<CXX_COMPILER_ID:GNU,Clang>:-Wall -Wextra -Wpedantic>
        $<$<CXX_COMPILER_ID:MSVC>:/W4>
)

add_library(project_opencv INTERFACE)
target_link_libraries(
    project_opencv
    INTERFACE
        opencv::opencv
)

file(GLOB APP_SOURCES CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/apps/*.cpp")

if(NOT APP_SOURCES)
    message(FATAL_ERROR "No application sources found in ${CMAKE_SOURCE_DIR}/apps")
endif()

foreach(app_source IN LISTS APP_SOURCES)
    get_filename_component(app_name "${app_source}" NAME_WE)

    add_executable("${app_name}" "${app_source}")
    target_link_libraries("${app_name}" PRIVATE project_warnings project_opencv)
    target_include_directories("${app_name}" PRIVATE "${CMAKE_SOURCE_DIR}/include")
    target_compile_features("${app_name}" PRIVATE cxx_std_20)
endforeach()
