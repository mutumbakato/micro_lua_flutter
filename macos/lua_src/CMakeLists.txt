cmake_minimum_required(VERSION 3.15)
project(lua_library LANGUAGES C)

# Lua core source files
set(LUA_CORE_SRC
    src/lapi.c
    src/lcode.c
    src/lctype.c
    src/ldebug.c
    src/ldo.c
    src/ldump.c
    src/lfunc.c
    src/lgc.c
    src/llex.c
    src/lmem.c
    src/lobject.c
    src/lopcodes.c
    src/lparser.c
    src/lstate.c
    src/lstring.c
    src/ltable.c
    src/ltm.c
    src/lundump.c
    src/lvm.c
    src/lzio.c
)

# Lua library source files
set(LUA_LIB_SRC
    src/lauxlib.c
    src/lbaselib.c
    src/lcorolib.c
    src/ldblib.c
    src/liolib.c
    src/lmathlib.c
    src/loadlib.c
    src/loslib.c
    src/lstrlib.c
    src/ltablib.c
    src/lutf8lib.c
    src/linit.c
)

# Build as shared library
add_library(micro_lua SHARED
    ${LUA_CORE_SRC}
    ${LUA_LIB_SRC}
)

# Platform-specific settings
if(WIN32)
    target_compile_definitions(micro_lua PRIVATE LUA_BUILD_AS_DLL)
endif()

if(ANDROID)
    # Android-specific: Don't use LUA_USE_POSIX or LUA_USE_LINUX
    # This avoids fseeko/ftello which require API 24+
    # Falls back to standard ISO C fseek/ftell which work on all Android versions
    target_link_libraries(micro_lua PUBLIC m dl)
elseif(UNIX AND NOT APPLE)
    target_compile_definitions(micro_lua PRIVATE LUA_USE_LINUX)
    target_link_libraries(micro_lua PUBLIC m dl)
elseif(APPLE)
    target_compile_definitions(micro_lua PRIVATE LUA_USE_MACOSX)
    target_link_libraries(micro_lua PUBLIC m)
elseif(WIN32)
    target_compile_definitions(micro_lua PRIVATE LUA_USE_WINDOWS)
endif()

# Include directory
target_include_directories(micro_lua PUBLIC src)

# Set output directory (only for non-Android builds)
if(NOT ANDROID)
    set_target_properties(micro_lua PROPERTIES
        LIBRARY_OUTPUT_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../"
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../"
    )
endif()
