import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'lua_state_interface.dart';

/// JavaScript bindings for Fengari (Lua VM in JavaScript)
@JS('fengari')
external JSObject? get _fengari;

@JS('fengari.lauxlib')
external JSObject? get _lauxlib;

@JS('fengari.lua')
external JSObject? get _lua;

@JS('fengari.to_jsstring')
external JSFunction? get _toJsString;

/// Web-based Lua execution state using Fengari (Lua VM in JavaScript)
class LuaStateWeb implements LuaStateInterface {
  bool _closed = false;
  JSObject? _L;
  final Map<String, dynamic> _fallbackGlobals = {};
  final bool _useFengari;

  LuaStateWeb() : _useFengari = _isFengariAvailable() {
    if (_useFengari) {
      _initializeFengari();
    } else {
      print('⚠️  Fengari not loaded. Using limited fallback implementation.');
      print('   For full Lua support on web, add this to your HTML:');
      print('   <script src="https://cdn.jsdelivr.net/npm/fengari-web@0.1.4/dist/fengari-web.js"></script>');
    }
  }

  static bool _isFengariAvailable() {
    return _fengari != null && _lauxlib != null && _lua != null;
  }

  void _initializeFengari() {
    try {
      // Create new Lua state using fengari
      final newState = _lauxlib?.callMethod('luaL_newstate'.toJS) as JSObject?;
      if (newState == null) {
        throw Exception('Failed to create Lua state');
      }
      _L = newState;

      // Open standard libraries
      _lauxlib?.callMethod('luaL_openlibs'.toJS, _L);
    } catch (e) {
      print('Failed to initialize Fengari: $e');
      rethrow;
    }
  }

  @override
  Future<LuaResult> doString(String script) async {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }

    if (_useFengari && _L != null) {
      return _doStringFengari(script);
    } else {
      return _doStringFallback(script);
    }
  }

  LuaResult _doStringFengari(String script) {
    try {
      // Load and execute the script
      final loadResult = _lauxlib?.callMethod(
        'luaL_loadstring'.toJS,
        _L,
        script.toJS,
      ) as int?;

      if (loadResult != 0) {
        // Error loading script
        final error = _getStringFromStack(-1);
        _lua?.callMethod('lua_settop'.toJS, _L, 0.toJS); // Clear stack
        return LuaResult.error(error);
      }

      // Execute the loaded chunk
      final execResult = _lua?.callMethod(
        'lua_pcall'.toJS,
        _L,
        0.toJS, // nargs
        (-1).toJS, // nresults (LUA_MULTRET)
        0.toJS, // errfunc
      ) as int?;

      if (execResult != 0) {
        // Runtime error
        final error = _getStringFromStack(-1);
        _lua?.callMethod('lua_settop'.toJS, _L, 0.toJS);
        return LuaResult.error(error);
      }

      // Get result from stack
      final top = _lua?.callMethod('lua_gettop'.toJS, _L) as int? ?? 0;
      dynamic result;

      if (top > 0) {
        result = _getValueFromStack(-1);
        _lua?.callMethod('lua_settop'.toJS, _L, 0.toJS); // Clear stack
      }

      return LuaResult.success(result);
    } catch (e) {
      return LuaResult.error(e.toString());
    }
  }

  LuaResult _doStringFallback(String script) {
    try {
      final result = _evalLuaScriptFallback(script);
      return LuaResult.success(result);
    } catch (e) {
      return LuaResult.error(e.toString());
    }
  }

  dynamic _getValueFromStack(int index) {
    final luaType = _lua?.callMethod('lua_type'.toJS, _L, index.toJS) as int?;

    switch (luaType) {
      case 0: // LUA_TNIL
        return null;
      case 1: // LUA_TBOOLEAN
        final boolVal = _lua?.callMethod('lua_toboolean'.toJS, _L, index.toJS);
        return (boolVal as int?) == 1;
      case 3: // LUA_TNUMBER
        return _lua?.callMethod('lua_tonumber'.toJS, _L, index.toJS) as num?;
      case 4: // LUA_TSTRING
        return _getStringFromStack(index);
      default:
        return null;
    }
  }

  String _getStringFromStack(int index) {
    try {
      if (_toJsString != null) {
        final result = _toJsString?.callAsFunction(
          null,
          _lua?.callMethod('lua_tostring'.toJS, _L, index.toJS),
        );
        return (result as JSString?)?.toDart ?? '';
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  dynamic _evalLuaScriptFallback(String script) {
    // Simple pattern matching for basic cases
    final trimmed = script.trim();

    // Handle return statements
    final returnMatch = RegExp(r'return\s+(.+)', multiLine: true, dotAll: true)
        .firstMatch(trimmed);
    if (returnMatch != null) {
      final expr = returnMatch.group(1)!.trim();

      // Handle string literals
      if (expr.startsWith('"') && expr.endsWith('"')) {
        return expr.substring(1, expr.length - 1);
      }
      if (expr.startsWith("'") && expr.endsWith("'")) {
        return expr.substring(1, expr.length - 1);
      }

      // Handle numbers
      final numVal = num.tryParse(expr);
      if (numVal != null) return numVal;

      // Handle simple arithmetic
      if (expr.contains('+')) {
        final parts = expr.split('+').map((e) => e.trim()).toList();
        if (parts.length == 2) {
          final a = num.tryParse(parts[0]);
          final b = num.tryParse(parts[1]);
          if (a != null && b != null) return a + b;
        }
      }

      // Handle string.upper() calls
      final upperMatch = RegExp(r'string\.upper\("([^"]+)"\)').firstMatch(expr);
      if (upperMatch != null) {
        return upperMatch.group(1)!.toUpperCase();
      }

      // Check globals
      if (_fallbackGlobals.containsKey(expr)) {
        return _fallbackGlobals[expr];
      }

      // Handle simple global operations
      final mulMatch = RegExp(r'(\w+)\s*\*\s*(\d+)').firstMatch(expr);
      if (mulMatch != null) {
        final varName = mulMatch.group(1)!;
        final multiplier = num.tryParse(mulMatch.group(2)!);
        if (_fallbackGlobals.containsKey(varName) && multiplier != null) {
          return (_fallbackGlobals[varName] as num) * multiplier;
        }
      }
    }

    throw Exception(
      'Web fallback: Limited Lua support. Include fengari.js for full functionality.\n'
      'Add to HTML: <script src="https://cdn.jsdelivr.net/npm/fengari-web@0.1.4/dist/fengari-web.js"></script>',
    );
  }

  @override
  void setGlobal(String name, dynamic value) {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }

    if (_useFengari && _L != null) {
      _setGlobalFengari(name, value);
    } else {
      _fallbackGlobals[name] = value;
    }
  }

  void _setGlobalFengari(String name, dynamic value) {
    try {
      // Push value onto stack
      if (value == null) {
        _lua?.callMethod('lua_pushnil'.toJS, _L);
      } else if (value is bool) {
        _lua?.callMethod('lua_pushboolean'.toJS, _L, (value ? 1 : 0).toJS);
      } else if (value is num) {
        _lua?.callMethod('lua_pushnumber'.toJS, _L, value.toJS);
      } else if (value is String) {
        _lua?.callMethod('lua_pushstring'.toJS, _L, value.toJS);
      } else {
        throw ArgumentError('Unsupported type: ${value.runtimeType}');
      }

      // Set global
      _lua?.callMethod('lua_setglobal'.toJS, _L, name.toJS);
    } catch (e) {
      throw Exception('Failed to set global: $e');
    }
  }

  @override
  dynamic getGlobal(String name) {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }

    if (_useFengari && _L != null) {
      return _getGlobalFengari(name);
    } else {
      return _fallbackGlobals[name];
    }
  }

  dynamic _getGlobalFengari(String name) {
    try {
      _lua?.callMethod('lua_getglobal'.toJS, _L, name.toJS);
      final value = _getValueFromStack(-1);
      _lua?.callMethod('lua_settop'.toJS, _L, (-2).toJS); // Pop value
      return value;
    } catch (e) {
      return null;
    }
  }

  @override
  void registerFunction(String name, LuaCallback callback) {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }

    throw UnimplementedError(
      'Lua-to-Dart callbacks are not yet implemented for Fengari. '
      'Use the WASM implementation instead.'
    );
  }

  @override
  void close() {
    if (!_closed) {
      if (_useFengari && _L != null) {
        try {
          _lua?.callMethod('lua_close'.toJS, _L);
        } catch (e) {
          print('Error closing Lua state: $e');
        }
        _L = null;
      }
      _fallbackGlobals.clear();
      _closed = true;
    }
  }

  @override
  void dispose() {
    close();
  }
}
