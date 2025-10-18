import 'dart:ffi' as ffi;
import 'dart:convert';
import 'package:ffi/ffi.dart';
import 'lua_ffi.dart';
import 'lua_state_interface.dart';

/// Native Lua execution state using FFI
class LuaStateNative implements LuaStateInterface {
  late final LuaStatePointer _L;
  bool _closed = false;

  // Global callback registry to keep Dart functions alive
  static final Map<int, LuaCallback> _callbackRegistry = {};
  static int _nextCallbackId = 0;

  // Registry for this specific state's callbacks
  final Map<String, int> _registeredFunctions = {};

  LuaStateNative() {
    _L = LuaFFI.luaL_newstate();
    if (_L == ffi.nullptr) {
      throw Exception('Failed to create Lua state');
    }
    // Open standard libraries
    LuaFFI.luaL_openlibs(_L);
  }

  /// Execute a Lua script
  Future<LuaResult> doString(String script) async {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }

    try {
      // Convert Dart string to C string
      final scriptPtr = _stringToNative(script);

      try {
        // Load the script
        final loadResult = LuaFFI.luaL_loadstring(_L, scriptPtr);

        if (loadResult != LuaStatus.LUA_OK) {
          final error = _getStringFromStack(-1);
          LuaFFI.lua_settop(_L, 0); // Clear stack
          return LuaResult.error(error);
        }

        // Execute the script
        final execResult = LuaFFI.lua_pcall(_L, 0, -1, 0);

        if (execResult != LuaStatus.LUA_OK) {
          final error = _getStringFromStack(-1);
          LuaFFI.lua_settop(_L, 0); // Clear stack
          return LuaResult.error(error);
        }

        // Get the result if there's anything on the stack
        final top = LuaFFI.lua_gettop(_L);
        dynamic result;

        if (top > 0) {
          result = _getValueFromStack(-1);
          LuaFFI.lua_settop(_L, 0); // Clear stack
        }

        return LuaResult.success(result);
      } finally {
        _freeNativeString(scriptPtr);
      }
    } catch (e) {
      return LuaResult.error(e.toString());
    }
  }

  /// Set a global variable in Lua
  void setGlobal(String name, dynamic value) {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }

    _pushValue(value);
    final namePtr = _stringToNative(name);
    try {
      LuaFFI.lua_setglobal(_L, namePtr);
    } finally {
      _freeNativeString(namePtr);
    }
  }

  /// Get a global variable from Lua
  dynamic getGlobal(String name) {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }

    final namePtr = _stringToNative(name);
    try {
      LuaFFI.lua_getglobal(_L, namePtr);
      final value = _getValueFromStack(-1);
      LuaFFI.lua_settop(_L, -2); // Pop the value
      return value;
    } finally {
      _freeNativeString(namePtr);
    }
  }

  /// Push a Dart value onto the Lua stack
  void _pushValue(dynamic value) {
    if (value == null) {
      LuaFFI.lua_pushnil(_L);
    } else if (value is bool) {
      LuaFFI.lua_pushboolean(_L, value ? 1 : 0);
    } else if (value is int) {
      LuaFFI.lua_pushnumber(_L, value.toDouble());
    } else if (value is double) {
      LuaFFI.lua_pushnumber(_L, value);
    } else if (value is String) {
      final strPtr = _stringToNative(value);
      LuaFFI.lua_pushstring(_L, strPtr);
      _freeNativeString(strPtr);
    } else {
      throw ArgumentError('Unsupported type: ${value.runtimeType}');
    }
  }

  /// Get a value from the Lua stack at the given index
  dynamic _getValueFromStack(int index) {
    final type = LuaFFI.lua_type(_L, index);

    switch (type) {
      case LuaType.LUA_TNIL:
        return null;
      case LuaType.LUA_TBOOLEAN:
        return LuaFFI.lua_toboolean(_L, index) != 0;
      case LuaType.LUA_TNUMBER:
        final isNum = calloc<ffi.Int>();
        try {
          final value = LuaFFI.lua_tonumberx(_L, index, isNum);
          return value;
        } finally {
          calloc.free(isNum);
        }
      case LuaType.LUA_TSTRING:
        return _getStringFromStack(index);
      default:
        return null;
    }
  }

  /// Get a string from the Lua stack at the given index
  String _getStringFromStack(int index) {
    final lenPtr = calloc<ffi.Size>();
    try {
      final strPtr = LuaFFI.lua_tolstring(_L, index, lenPtr);
      if (strPtr == ffi.nullptr) {
        return '';
      }
      final len = lenPtr.value;
      return _nativeToString(strPtr, len);
    } finally {
      calloc.free(lenPtr);
    }
  }

  /// Convert a Dart string to a native C string
  ffi.Pointer<ffi.Char> _stringToNative(String str) {
    final units = utf8.encode(str);
    final result = calloc<ffi.Char>(units.length + 1);
    final nativeString = result.cast<ffi.Uint8>().asTypedList(units.length + 1);
    nativeString.setAll(0, units);
    nativeString[units.length] = 0; // null terminator
    return result;
  }

  /// Convert a native C string to a Dart string
  String _nativeToString(ffi.Pointer<ffi.Char> str, int length) {
    if (str == ffi.nullptr) return '';
    final units = str.cast<ffi.Uint8>().asTypedList(length);
    return utf8.decode(units);
  }

  /// Free a native C string
  void _freeNativeString(ffi.Pointer<ffi.Char> ptr) {
    calloc.free(ptr);
  }

  @override
  void registerFunction(String name, LuaCallback callback) {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }

    // Store callback with unique ID
    final callbackId = _nextCallbackId++;
    _callbackRegistry[callbackId] = callback;
    _registeredFunctions[name] = callbackId;

    // Create C function pointer - this calls our static dispatcher
    final cFunction = ffi.Pointer.fromFunction<LuaCFunctionNative>(
      _luaCallbackDispatcher,
      0, // Error return value
    );

    // Push the C function to Lua stack with callback ID as upvalue
    LuaFFI.lua_pushlightuserdata(_L, ffi.Pointer.fromAddress(callbackId));
    LuaFFI.lua_pushcclosure(_L, cFunction, 1); // 1 upvalue

    // Set it as a global variable in Lua
    final namePtr = _stringToNative(name);
    try {
      LuaFFI.lua_setglobal(_L, namePtr);
    } finally {
      _freeNativeString(namePtr);
    }
  }

  /// Static dispatcher that routes Lua calls to the correct Dart callback
  static int _luaCallbackDispatcher(LuaStatePointer L) {
    try {
      // Get callback ID from upvalue (light userdata at index 1 in upvalue)
      final upvaluePtr = LuaFFI.lua_touserdata(L, LuaFFI.lua_upvalueindex(1));
      final callbackId = upvaluePtr.address;

      // Get the callback from registry
      final callback = _callbackRegistry[callbackId];
      if (callback == null) {
        // Push error message
        final errorMsg = 'Callback not found for ID: $callbackId';
        final errorPtr = errorMsg.toNativeUtf8().cast<ffi.Char>();
        LuaFFI.lua_pushstring(L, errorPtr);
        calloc.free(errorPtr);
        LuaFFI.lua_error(L); // This never returns
        return 0;
      }

      // Get number of arguments
      final nargs = LuaFFI.lua_gettop(L);

      // Extract arguments from Lua stack
      final args = <dynamic>[];
      for (int i = 1; i <= nargs; i++) {
        args.add(_extractValueFromStack(L, i));
      }

      // Call the Dart callback
      final result = callback(args);

      // Push result back to Lua
      _pushValueToStack(L, result);

      // Return number of results (1)
      return 1;
    } catch (e) {
      // Push error to Lua
      final errorMsg = 'Dart callback error: $e';
      final errorPtr = errorMsg.toNativeUtf8().cast<ffi.Char>();
      LuaFFI.lua_pushstring(L, errorPtr);
      calloc.free(errorPtr);
      LuaFFI.lua_error(L);
      return 0;
    }
  }

  /// Extract a value from the Lua stack at the given index
  static dynamic _extractValueFromStack(LuaStatePointer L, int index) {
    final type = LuaFFI.lua_type(L, index);

    switch (type) {
      case LuaType.LUA_TNIL:
        return null;
      case LuaType.LUA_TBOOLEAN:
        return LuaFFI.lua_toboolean(L, index) != 0;
      case LuaType.LUA_TNUMBER:
        final isNum = calloc<ffi.Int>();
        try {
          final value = LuaFFI.lua_tonumberx(L, index, isNum);
          return value;
        } finally {
          calloc.free(isNum);
        }
      case LuaType.LUA_TSTRING:
        final lenPtr = calloc<ffi.Size>();
        try {
          final strPtr = LuaFFI.lua_tolstring(L, index, lenPtr);
          if (strPtr == ffi.nullptr) return '';
          final len = lenPtr.value;
          final units = strPtr.cast<ffi.Uint8>().asTypedList(len);
          return utf8.decode(units);
        } finally {
          calloc.free(lenPtr);
        }
      default:
        return null;
    }
  }

  /// Push a Dart value to the Lua stack
  static void _pushValueToStack(LuaStatePointer L, dynamic value) {
    if (value == null) {
      LuaFFI.lua_pushnil(L);
    } else if (value is bool) {
      LuaFFI.lua_pushboolean(L, value ? 1 : 0);
    } else if (value is int) {
      LuaFFI.lua_pushnumber(L, value.toDouble());
    } else if (value is double) {
      LuaFFI.lua_pushnumber(L, value);
    } else if (value is String) {
      final strPtr = value.toNativeUtf8().cast<ffi.Char>();
      LuaFFI.lua_pushstring(L, strPtr);
      calloc.free(strPtr);
    } else {
      // For unsupported types, convert to string
      final str = value.toString();
      final strPtr = str.toNativeUtf8().cast<ffi.Char>();
      LuaFFI.lua_pushstring(L, strPtr);
      calloc.free(strPtr);
    }
  }

  /// Close the Lua state and free resources
  @override
  void close() {
    if (!_closed) {
      LuaFFI.lua_close(_L);
      _closed = true;
    }
  }

  /// Dispose of resources
  @override
  void dispose() {
    close();
  }
}
