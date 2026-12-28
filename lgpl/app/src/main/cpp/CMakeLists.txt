cmake_minimum_required(VERSION 3.22.1)
project(kastl_mpv LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

if(NOT DEFINED MPV_PREFIX OR NOT EXISTS "${MPV_PREFIX}/include/mpv/client.h")
    message(FATAL_ERROR "MPV_PREFIX must point to an LGPL libmpv sysroot containing include/mpv/client.h")
endif()

add_library(mpv SHARED IMPORTED)
set_target_properties(mpv PROPERTIES
    IMPORTED_LOCATION "${MPV_PREFIX}/lib/libmpv.so"
    INTERFACE_INCLUDE_DIRECTORIES "${MPV_PREFIX}/include"
)

if(EXISTS "${MPV_PREFIX}/lib/libavcodec.so")
    add_library(avcodec SHARED IMPORTED)
    set_target_properties(avcodec PROPERTIES
        IMPORTED_LOCATION "${MPV_PREFIX}/lib/libavcodec.so"
    )
endif()

add_library(kastl_mpv SHARED
    kastl_mpv_jni.c
)

target_include_directories(kastl_mpv PRIVATE
    "${MPV_PREFIX}/include"
)

target_compile_options(kastl_mpv PRIVATE
    -Wall
    -Wextra
    -Werror=implicit-function-declaration
    -fvisibility=hidden
)

find_library(android-lib android REQUIRED)
find_library(log-lib log REQUIRED)
find_library(dl-lib dl)

target_link_libraries(kastl_mpv PRIVATE
    mpv
    ${android-lib}
    ${log-lib}
)

if(TARGET avcodec)
    target_link_libraries(kastl_mpv PRIVATE avcodec)
endif()

if(dl-lib)
    target_link_libraries(kastl_mpv PRIVATE ${dl-lib})
endif()
