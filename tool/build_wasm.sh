#!/bin/bash

# Build Lua as WebAssembly using Emscripten
set -e

echo "Building Lua 5.4.7 as WebAssembly..."

# Check if emscripten is installed
if ! command -v emcc &> /dev/null; then
    echo "Error: Emscripten (emcc) not found!"
    echo ""
    echo "Please install Emscripten first:"
    echo "  https://emscripten.org/docs/getting_started/downloads.html"
    echo ""
    echo "Quick install:"
    echo "  git clone https://github.com/emscripten-core/emsdk.git"
    echo "  cd emsdk"
    echo "  ./emsdk install latest"
    echo "  ./emsdk activate latest"
    echo "  source ./emsdk_env.sh"
    exit 1
fi

# Navigate to project src directory
cd "$(dirname "$0")/../src"

# Navigate to Lua source subdirectory
cd src

# List of Lua source files (excluding lua.c and luac.c which have main())
LUA_CORE="lapi.c lcode.c lctype.c ldebug.c ldo.c ldump.c lfunc.c lgc.c llex.c \
          lmem.c lobject.c lopcodes.c lparser.c lstate.c lstring.c ltable.c \
          ltm.c lundump.c lvm.c lzio.c"

LUA_LIB="lauxlib.c lbaselib.c lcorolib.c ldblib.c liolib.c lmathlib.c \
         loadlib.c loslib.c lstrlib.c ltablib.c lutf8lib.c linit.c"

# JavaScript bridge for callbacks
LUA_BRIDGE="../lua_js_bridge.c"

# Compile to WebAssembly
echo "Compiling Lua sources with JS bridge to WASM..."
emcc $LUA_CORE $LUA_LIB $LUA_BRIDGE \
    -o ../../web/lua.js \
    -s WASM=1 \
    -s EXPORTED_RUNTIME_METHODS='["ccall","cwrap","getValue","setValue","UTF8ToString","stringToUTF8","lengthBytesUTF8"]' \
    -s EXPORTED_FUNCTIONS='["_luaL_newstate","_lua_close","_luaL_openlibs","_luaL_loadstring","_lua_pcallk","_lua_tolstring","_lua_tonumberx","_lua_toboolean","_lua_type","_lua_settop","_lua_gettop","_lua_pushnumber","_lua_pushstring","_lua_pushboolean","_lua_pushnil","_lua_getglobal","_lua_setglobal","_lua_register_dart_callback","_malloc","_free"]' \
    -s ALLOW_MEMORY_GROWTH=1 \
    -s MODULARIZE=1 \
    -s EXPORT_NAME='createLuaModule' \
    -O3

echo ""
echo "✅ WASM build completed successfully!"
echo ""
echo "Generated files:"
echo "  - web/lua.js    (JavaScript loader)"
echo "  - web/lua.wasm  (WebAssembly binary)"
echo ""
echo "To use in your web app, include:"
echo '  <script src="lua.js"></script>'
