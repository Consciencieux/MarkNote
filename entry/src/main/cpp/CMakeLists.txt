cmake_minimum_required(VERSION 3.5)
project(document)
add_library(document SHARED document.cpp)
target_link_libraries(document PUBLIC libace_napi.z.so)
