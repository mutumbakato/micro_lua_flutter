import 'dart:ffi' as ffi;
import 'dart:io' show Platform;

// Lua C API types
typedef LuaStatePointer = ffi.Pointer<ffi.Void>;

// Lua C function signatures
typedef LuaLNewStateNative = LuaStatePointer Function();
typedef LuaLNewStateDart = LuaStatePointer Function();

typedef LuaCloseNative = ffi.Void Function(LuaStatePointer);
typedef LuaCloseDart = void Function(LuaStatePointer);

typedef LuaLOpenLibsNative = ffi.Void Function(LuaStatePointer);
typedef LuaLOpenLibsDart = void Function(LuaStatePointer);

typedef LuaLLoadStringNative = ffi.Int Function(
    LuaStatePointer, ffi.Pointer<ffi.Char>);
typedef LuaLLoadStringDart = int Function(
    LuaStatePointer, ffi.Pointer<ffi.Char>);

typedef LuaPCallNative = ffi.Int Function(
    LuaStatePointer, ffi.Int, ffi.Int, ffi.Int);
typedef LuaPCallDart = int Function(LuaStatePointer, int, int, int);

typedef LuaToStringNative = ffi.Pointer<ffi.Char> Function(
    LuaStatePointer, ffi.Int, ffi.Pointer<ffi.Size>);
typedef LuaToStringDart = ffi.Pointer<ffi.Char> Function(
    LuaStatePointer, int, ffi.Pointer<ffi.Size>);

typedef LuaToNumberNative = ffi.Double Function(
    LuaStatePointer, ffi.Int, ffi.Pointer<ffi.Int>);
typedef LuaToNumberDart = double Function(
    LuaStatePointer, int, ffi.Pointer<ffi.Int>);

typedef LuaToBooleanNative = ffi.Int Function(LuaStatePointer, ffi.Int);
typedef LuaToBooleanDart = int Function(LuaStatePointer, int);

typedef LuaIsNilNative = ffi.Int Function(LuaStatePointer, ffi.Int);
typedef LuaIsNilDart = int Function(LuaStatePointer, int);

typedef LuaTypeNative = ffi.Int Function(LuaStatePointer, ffi.Int);
typedef LuaTypeDart = int Function(LuaStatePointer, int);

typedef LuaSetTopNative = ffi.Void Function(LuaStatePointer, ffi.Int);
typedef LuaSetTopDart = void Function(LuaStatePointer, int);

typedef LuaGetTopNative = ffi.Int Function(LuaStatePointer);
typedef LuaGetTopDart = int Function(LuaStatePointer);

typedef LuaPushNumberNative = ffi.Void Function(LuaStatePointer, ffi.Double);
typedef LuaPushNumberDart = void Function(LuaStatePointer, double);

typedef LuaPushStringNative = ffi.Void Function(
    LuaStatePointer, ffi.Pointer<ffi.Char>);
typedef LuaPushStringDart = void Function(
    LuaStatePointer, ffi.Pointer<ffi.Char>);

typedef LuaPushBooleanNative = ffi.Void Function(LuaStatePointer, ffi.Int);
typedef LuaPushBooleanDart = void Function(LuaStatePointer, int);

typedef LuaPushNilNative = ffi.Void Function(LuaStatePointer);
typedef LuaPushNilDart = void Function(LuaStatePointer);

typedef LuaGetGlobalNative = ffi.Int Function(
    LuaStatePointer, ffi.Pointer<ffi.Char>);
typedef LuaGetGlobalDart = int Function(LuaStatePointer, ffi.Pointer<ffi.Char>);

typedef LuaSetGlobalNative = ffi.Void Function(
    LuaStatePointer, ffi.Pointer<ffi.Char>);
typedef LuaSetGlobalDart = void Function(LuaStatePointer, ffi.Pointer<ffi.Char>);

// Lua C function type for callbacks
typedef LuaCFunctionNative = ffi.Int Function(LuaStatePointer);
typedef LuaCFunctionDart = int Function(LuaStatePointer);

typedef LuaPushCClosureNative = ffi.Void Function(
    LuaStatePointer, ffi.Pointer<ffi.NativeFunction<LuaCFunctionNative>>, ffi.Int);
typedef LuaPushCClosureDart = void Function(
    LuaStatePointer, ffi.Pointer<ffi.NativeFunction<LuaCFunctionNative>>, int);

typedef LuaSetFieldNative = ffi.Void Function(
    LuaStatePointer, ffi.Int, ffi.Pointer<ffi.Char>);
typedef LuaSetFieldDart = void Function(LuaStatePointer, int, ffi.Pointer<ffi.Char>);

typedef LuaPushLightUserDataNative = ffi.Void Function(
    LuaStatePointer, ffi.Pointer<ffi.Void>);
typedef LuaPushLightUserDataDart = void Function(
    LuaStatePointer, ffi.Pointer<ffi.Void>);

typedef LuaToUserDataNative = ffi.Pointer<ffi.Void> Function(
    LuaStatePointer, ffi.Int);
typedef LuaToUserDataDart = ffi.Pointer<ffi.Void> Function(LuaStatePointer, int);

typedef LuaErrorNative = ffi.Int Function(LuaStatePointer);
typedef LuaErrorDart = int Function(LuaStatePointer);

/// Lua FFI bindings wrapper
class LuaFFI {
  static final ffi.DynamicLibrary _dylib = _loadLibrary();

  static ffi.DynamicLibrary _loadLibrary() {
    if (Platform.isAndroid) {
      return ffi.DynamicLibrary.open('libmicro_lua.so');
    } else if (Platform.isIOS) {
      // For iOS, symbols are linked at build time
      return ffi.DynamicLibrary.process();
    } else if (Platform.isMacOS) {
      // Try to load from package directory first, then process
      try {
        return ffi.DynamicLibrary.open('libmicro_lua.dylib');
      } catch (e) {
        try {
          return ffi.DynamicLibrary.process();
        } catch (_) {
          rethrow;
        }
      }
    } else if (Platform.isWindows) {
      return ffi.DynamicLibrary.open('micro_lua.dll');
    } else if (Platform.isLinux) {
      return ffi.DynamicLibrary.open('libmicro_lua.so');
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // Lua state management
  static final LuaLNewStateDart luaL_newstate =
      _dylib.lookupFunction<LuaLNewStateNative, LuaLNewStateDart>(
          'luaL_newstate');

  static final LuaCloseDart lua_close =
      _dylib.lookupFunction<LuaCloseNative, LuaCloseDart>('lua_close');

  static final LuaLOpenLibsDart luaL_openlibs =
      _dylib.lookupFunction<LuaLOpenLibsNative, LuaLOpenLibsDart>(
          'luaL_openlibs');

  // Script execution
  static final LuaLLoadStringDart luaL_loadstring =
      _dylib.lookupFunction<LuaLLoadStringNative, LuaLLoadStringDart>(
          'luaL_loadstring');

  static final LuaPCallDart lua_pcall =
      _dylib.lookupFunction<LuaPCallNative, LuaPCallDart>('lua_pcallk');

  // Stack manipulation
  static final LuaSetTopDart lua_settop =
      _dylib.lookupFunction<LuaSetTopNative, LuaSetTopDart>('lua_settop');

  static final LuaGetTopDart lua_gettop =
      _dylib.lookupFunction<LuaGetTopNative, LuaGetTopDart>('lua_gettop');

  // Value getters
  static final LuaToStringDart lua_tolstring =
      _dylib.lookupFunction<LuaToStringNative, LuaToStringDart>('lua_tolstring');

  static final LuaToNumberDart lua_tonumberx =
      _dylib.lookupFunction<LuaToNumberNative, LuaToNumberDart>('lua_tonumberx');

  static final LuaToBooleanDart lua_toboolean =
      _dylib.lookupFunction<LuaToBooleanNative, LuaToBooleanDart>(
          'lua_toboolean');

  static final LuaTypeDart lua_type =
      _dylib.lookupFunction<LuaTypeNative, LuaTypeDart>('lua_type');

  // Value pushers
  static final LuaPushNumberDart lua_pushnumber =
      _dylib.lookupFunction<LuaPushNumberNative, LuaPushNumberDart>(
          'lua_pushnumber');

  static final LuaPushStringDart lua_pushstring =
      _dylib.lookupFunction<LuaPushStringNative, LuaPushStringDart>(
          'lua_pushstring');

  static final LuaPushBooleanDart lua_pushboolean =
      _dylib.lookupFunction<LuaPushBooleanNative, LuaPushBooleanDart>(
          'lua_pushboolean');

  static final LuaPushNilDart lua_pushnil =
      _dylib.lookupFunction<LuaPushNilNative, LuaPushNilDart>('lua_pushnil');

  // Global variable access
  static final LuaGetGlobalDart lua_getglobal =
      _dylib.lookupFunction<LuaGetGlobalNative, LuaGetGlobalDart>(
          'lua_getglobal');

  static final LuaSetGlobalDart lua_setglobal =
      _dylib.lookupFunction<LuaSetGlobalNative, LuaSetGlobalDart>(
          'lua_setglobal');

  // C function registration for callbacks
  static final LuaPushCClosureDart lua_pushcclosure =
      _dylib.lookupFunction<LuaPushCClosureNative, LuaPushCClosureDart>(
          'lua_pushcclosure');

  static final LuaPushLightUserDataDart lua_pushlightuserdata =
      _dylib.lookupFunction<LuaPushLightUserDataNative, LuaPushLightUserDataDart>(
          'lua_pushlightuserdata');

  static final LuaToUserDataDart lua_touserdata =
      _dylib.lookupFunction<LuaToUserDataNative, LuaToUserDataDart>(
          'lua_touserdata');

  static final LuaSetFieldDart lua_setfield =
      _dylib.lookupFunction<LuaSetFieldNative, LuaSetFieldDart>(
          'lua_setfield');

  static final LuaErrorDart lua_error =
      _dylib.lookupFunction<LuaErrorNative, LuaErrorDart>('lua_error');

  /// Calculate upvalue index (Lua macro: lua_upvalueindex(i))
  static int lua_upvalueindex(int i) {
    const LUA_REGISTRYINDEX = -1001000;
    return LUA_REGISTRYINDEX - i;
  }
}

// Lua types
class LuaType {
  static const int LUA_TNONE = -1;
  static const int LUA_TNIL = 0;
  static const int LUA_TBOOLEAN = 1;
  static const int LUA_TLIGHTUSERDATA = 2;
  static const int LUA_TNUMBER = 3;
  static const int LUA_TSTRING = 4;
  static const int LUA_TTABLE = 5;
  static const int LUA_TFUNCTION = 6;
  static const int LUA_TUSERDATA = 7;
  static const int LUA_TTHREAD = 8;
}

// Lua status codes
class LuaStatus {
  static const int LUA_OK = 0;
  static const int LUA_YIELD = 1;
  static const int LUA_ERRRUN = 2;
  static const int LUA_ERRSYNTAX = 3;
  static const int LUA_ERRMEM = 4;
  static const int LUA_ERRERR = 5;
}
