#!/bin/bash

# Build script for Lua native library
set -e

echo "Building Lua 5.4.7 native library..."

# Determine platform
if [[ "$OSTYPE" == "darwin"* ]]; then
    PLATFORM="macosx"
    LIB_EXT="dylib"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    PLATFORM="linux"
    LIB_EXT="so"
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "win32" ]]; then
    PLATFORM="mingw"
    LIB_EXT="dll"
else
    echo "Unsupported platform: $OSTYPE"
    exit 1
fi

echo "Platform: $PLATFORM"

# Navigate to Lua source directory
cd "$(dirname "$0")/../src/src"

# List of object files for the library (excluding lua.o and luac.o which have main())
LIB_OBJS="lapi.o lcode.o lctype.o ldebug.o ldo.o ldump.o lfunc.o lgc.o llex.o lmem.o lobject.o lopcodes.o lparser.o lstate.o lstring.o ltable.o ltm.o lundump.o lvm.o lzio.o lauxlib.o lbaselib.o lcorolib.o ldblib.o liolib.o lmathlib.o loadlib.o loslib.o lstrlib.o ltablib.o lutf8lib.o linit.o"

# Build Lua as a shared library
if [[ "$PLATFORM" == "macosx" ]]; then
    # macOS build
    make all MYCFLAGS="-fPIC" MYLDFLAGS="-dynamiclib" PLAT=macosx

    # Create shared library (excluding lua.o and luac.o)
    gcc -dynamiclib -o ../../libmicro_lua.dylib $LIB_OBJS -lm

elif [[ "$PLATFORM" == "linux" ]]; then
    # Linux build
    make all MYCFLAGS="-fPIC" PLAT=linux

    # Create shared library (excluding lua.o and luac.o)
    gcc -shared -o ../../libmicro_lua.so $LIB_OBJS -lm -ldl

elif [[ "$PLATFORM" == "mingw" ]]; then
    # Windows build
    make all PLAT=mingw

    # Create DLL (excluding lua.o and luac.o)
    gcc -shared -o ../../micro_lua.dll $LIB_OBJS
fi

echo "Lua library built successfully!"
echo "Library location: $(dirname "$0")/../libmicro_lua.$LIB_EXT"
