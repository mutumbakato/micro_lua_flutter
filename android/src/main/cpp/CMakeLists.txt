cmake_minimum_required(VERSION 3.10)
project(micro_lua LANGUAGES C)

# Build Lua library from the shared src directory
add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../../../../src ${CMAKE_CURRENT_BINARY_DIR}/lua)
