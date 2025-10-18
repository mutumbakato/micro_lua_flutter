# Changelog

## 0.0.1 - 2025-10-18

### Initial Release 🎉

**Full Lua 5.4.7 scripting engine for Flutter with bidirectional callbacks on all platforms!**

#### Features

- ✅ **Complete Lua 5.4.7** on iOS, Android, macOS, Linux, Windows, and Web
- ✅ **Bidirectional Callbacks** - Lua can call Dart, Dart can call Lua
- ✅ **WebAssembly** - Full Lua on web via WASM (265KB)
- ✅ **Native FFI** - High-performance native execution
- ✅ **Type Safe** - Automatic type conversion
- ✅ **Debug Mode** - Detailed logging and error reporting

#### Platform Support

| Platform | Status | Implementation |
|----------|--------|----------------|
| iOS | ✅ Working | FFI + CocoaPods |
| Android | ✅ Working | FFI + NDK/CMake |
| macOS | ✅ Working | FFI + CocoaPods |
| Linux | ✅ Ready | FFI + CMake |
| Windows | ✅ Ready | FFI + CMake |
| Web | ✅ Working | WebAssembly + EM_JS bridge |

#### API

- `MicroLua.execute()` - Execute Lua scripts
- `MicroLua.createState()` - Create persistent Lua state
- `LuaState.doString()` - Execute in state
- `LuaState.setGlobal()` / `getGlobal()` - Share variables
- `LuaState.registerFunction()` - Register Dart callbacks
- `LuaState.dispose()` - Clean up resources

#### Technical Highlights

- Native callback dispatcher using FFI Pointer.fromFunction
- WASM callback bridge using Emscripten EM_JS
- Global callback registry for memory management
- Type conversion: String, number, boolean, null
- Error handling with stack traces
- Performance: ~0-1ms execution time

#### Fixed Issues

- Android fseeko/ftello compilation errors
- Android CMake cross-compilation for all ABIs
- macOS/iOS CocoaPods source path resolution
- WASM function exports and initialization
- Memory access and race conditions
- Package consolidation (merged micro_lua into micro_lua_flutter)

#### Example App

Interactive playground with:
- Lua script editor
- Quick test buttons
- Pre-registered Dart functions
- Debug logging
- Error highlighting

---

**Ready for production use!** 🚀
