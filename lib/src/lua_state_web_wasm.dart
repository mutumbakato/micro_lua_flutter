import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/foundation.dart';
import 'lua_state_interface.dart';

/// JavaScript bindings for Lua WASM module
@JS('_luaModule')
external JSObject? get _wasmModule;

@JS('_luaModuleReady')
external bool? get _wasmModuleReady;

/// Web implementation using Lua compiled to WebAssembly
///
/// This implementation provides full Lua 5.4.7 functionality on web
/// by using a WebAssembly-compiled version of Lua.
///
/// To use:
/// 1. Build WASM: `./tool/build_wasm.sh`
/// 2. Include in HTML: `<script src="lua.js"></script>`
class LuaStateWebWasm implements LuaStateInterface {
  bool _closed = false;
  JSNumber? _L; // Lua state pointer
  final Map<String, dynamic> _fallbackGlobals = {};
  bool _initialized = false;
  bool _wasmAvailable = false;

  // Callback registry for Dart functions
  final Map<String, LuaCallback> _callbacks = {};
  int _nextCallbackId = 0;

  LuaStateWebWasm() {
    // Don't initialize yet - do it lazily on first use
  }

  void _ensureInitialized() {
    if (_initialized) return;
    _initialized = true;

    if (_isWasmAvailable()) {
      _wasmAvailable = true;
      _initializeWasmState();
    } else {
      _wasmAvailable = false;
      print('❌ Lua WASM module not loaded!');
      print('   MicroLua requires WASM for web support.');
      print('   To use Lua on web:');
      print('   1. Build WASM: ./tool/build_wasm.sh');
      print('   2. Add to HTML: <script src="lua.js"></script>');
      print('   3. Ensure WASM files are in your web directory');
    }
  }

  static bool _isWasmAvailable() {
    try {
      final ready = _wasmModuleReady;
      final module = _wasmModule;
      return ready == true && module != null;
    } catch (e) {
      return false;
    }
  }

  void _initializeWasmState() {
    try {
      final module = _wasmModule;
      if (module == null) {
        throw Exception('WASM module is null');
      }

      print('📦 Module object type: ${module.runtimeType}');

      // Try to use cwrap which is simpler
      final cwrap = module.getProperty('cwrap'.toJS);
      if (cwrap == null || cwrap is! JSFunction) {
        throw Exception('cwrap not available or not a function');
      }

      print('✅ cwrap is available');

      // Wrap the Lua C functions
      final luaL_newstate_wrapped = cwrap.callAsFunction(
        module,
        'luaL_newstate'.toJS,
        'number'.toJS,
        <JSAny?>[].toJS,
      ) as JSFunction?;

      if (luaL_newstate_wrapped == null) {
        throw Exception('Failed to wrap luaL_newstate');
      }

      print('✅ luaL_newstate wrapped');

      // Create new Lua state
      final statePtr = luaL_newstate_wrapped.callAsFunction(module);
      _L = statePtr as JSNumber?;

      if (_L == null || _L!.toDartInt == 0) {
        throw Exception('Failed to create Lua state');
      }

      print('✅ Lua state created: ${_L!.toDartInt}');

      // Wrap and call luaL_openlibs
      final luaL_openlibs_wrapped = cwrap.callAsFunction(
        module,
        'luaL_openlibs'.toJS,
        null,
        <JSAny?>[_L].toJS,
      ) as JSFunction?;

      if (luaL_openlibs_wrapped != null) {
        luaL_openlibs_wrapped.callAsFunction(module, _L);
        print('✅ Standard libraries loaded');
      }

      print('✅ Lua WASM state initialized successfully');
    } catch (e) {
      print('❌ Failed to initialize Lua WASM state: $e');
      _L = null;
      _wasmAvailable = false;
    }
  }

  @override
  Future<LuaResult> doString(String script) async {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }

    _ensureInitialized();

    if (!_wasmAvailable || _L == null) {
      return LuaResult.error(
        'Lua WASM module is not available. '
        'Please ensure lua.js and lua.wasm are included in your web directory '
        'and loaded before the Flutter app starts.'
      );
    }

    return _doStringWasm(script);
  }

  LuaResult _doStringWasm(String script) {
    try {
      final module = _wasmModule;
      if (module == null || _L == null) {
        return LuaResult.error('WASM module not initialized');
      }

      // Use ccall for direct function calls (better for functions with many parameters)
      final ccall = module.getProperty('ccall'.toJS) as JSFunction?;
      if (ccall == null) {
        return LuaResult.error('ccall not available');
      }

      // Load the script: luaL_loadstring(L, script)
      final loadResult = ccall.callAsFunction(
        null,
        'luaL_loadstring'.toJS,
        'number'.toJS,
        <JSAny?>['number'.toJS, 'string'.toJS].toJS,
        <JSAny?>[_L, script.toJS].toJS,
      ) as JSNumber?;

      if (loadResult != null && loadResult.toDartInt != 0) {
        // Error loading script - get error message from stack
        final error = _getStringFromStack(-1);
        _popStack(1);
        return LuaResult.error(error ?? 'Failed to load Lua script');
      }

      // Execute: lua_pcallk(L, 0, LUA_MULTRET, 0, 0, NULL)
      final execResult = ccall.callAsFunction(
        null,
        'lua_pcallk'.toJS,
        'number'.toJS,
        <JSAny?>['number'.toJS, 'number'.toJS, 'number'.toJS, 'number'.toJS, 'number'.toJS, 'number'.toJS].toJS,
        <JSAny?>[_L, 0.toJS, (-1).toJS, 0.toJS, 0.toJS, 0.toJS].toJS,
      ) as JSNumber?;

      if (execResult != null && execResult.toDartInt != 0) {
        // Runtime error - get error message
        final error = _getStringFromStack(-1);
        _popStack(1);
        return LuaResult.error(error ?? 'Lua runtime error');
      }

      // Get result from top of stack
      final top = _getTop();
      dynamic result;

      if (top > 0) {
        result = _getValueFromStack(-1);
        _popStack(1);
      }

      return LuaResult.success(result);
    } catch (e) {
      return LuaResult.error('WASM execution error: $e');
    }
  }

  int _getTop() {
    try {
      final module = _wasmModule;
      if (module == null || _L == null) return 0;

      final ccall = module.getProperty('ccall'.toJS) as JSFunction?;
      if (ccall == null) return 0;

      final result = ccall.callAsFunction(
        null,
        'lua_gettop'.toJS,
        'number'.toJS,
        <JSAny?>['number'.toJS].toJS,
        <JSAny?>[_L].toJS,
      ) as JSNumber?;

      return result?.toDartInt ?? 0;
    } catch (e) {
      return 0;
    }
  }

  void _popStack(int n) {
    try {
      final module = _wasmModule;
      if (module == null || _L == null) return;

      final ccall = module.getProperty('ccall'.toJS) as JSFunction?;
      if (ccall == null) return;

      ccall.callAsFunction(
        null,
        'lua_settop'.toJS,
        null,
        <JSAny?>['number'.toJS, 'number'.toJS].toJS,
        <JSAny?>[_L, (-n - 1).toJS].toJS,
      );
    } catch (e) {
      // Ignore
    }
  }

  String? _getStringFromStack(int index) {
    try {
      final module = _wasmModule;
      if (module == null || _L == null) return null;

      final ccall = module.getProperty('ccall'.toJS) as JSFunction?;
      if (ccall == null) return null;

      final result = ccall.callAsFunction(
        null,
        'lua_tolstring'.toJS,
        'string'.toJS,
        <JSAny?>['number'.toJS, 'number'.toJS, 'number'.toJS].toJS,
        <JSAny?>[_L, index.toJS, 0.toJS].toJS,
      );

      return (result as JSString?)?.toDart;
    } catch (e) {
      return null;
    }
  }

  dynamic _getValueFromStack(int index) {
    try {
      final module = _wasmModule;
      if (module == null || _L == null) return null;

      final ccall = module.getProperty('ccall'.toJS) as JSFunction?;
      if (ccall == null) return null;

      // Get the type of the value
      final luaType = ccall.callAsFunction(
        null,
        'lua_type'.toJS,
        'number'.toJS,
        <JSAny?>['number'.toJS, 'number'.toJS].toJS,
        <JSAny?>[_L, index.toJS].toJS,
      ) as JSNumber?;

      final typeCode = luaType?.toDartInt ?? -1;

      switch (typeCode) {
        case 0: // LUA_TNIL
          return null;
        case 1: // LUA_TBOOLEAN
          final result = ccall.callAsFunction(
            null,
            'lua_toboolean'.toJS,
            'number'.toJS,
            <JSAny?>['number'.toJS, 'number'.toJS].toJS,
            <JSAny?>[_L, index.toJS].toJS,
          ) as JSNumber?;
          return result?.toDartInt == 1;
        case 3: // LUA_TNUMBER
          final result = ccall.callAsFunction(
            null,
            'lua_tonumberx'.toJS,
            'number'.toJS,
            <JSAny?>['number'.toJS, 'number'.toJS, 'number'.toJS].toJS,
            <JSAny?>[_L, index.toJS, 0.toJS].toJS,
          ) as JSNumber?;
          return result?.toDartDouble;
        case 4: // LUA_TSTRING
          return _getStringFromStack(index);
        default:
          return null;
      }
    } catch (e) {
      return null;
    }
  }

  @override
  void setGlobal(String name, dynamic value) {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }
    _ensureInitialized();

    if (!_wasmAvailable || _L == null) {
      throw StateError('Lua WASM module not available');
    }

    // TODO: Implement setGlobal with WASM
    _fallbackGlobals[name] = value;
  }

  @override
  dynamic getGlobal(String name) {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }
    _ensureInitialized();

    if (!_wasmAvailable || _L == null) {
      throw StateError('Lua WASM module not available');
    }

    // TODO: Implement getGlobal with WASM
    return _fallbackGlobals[name];
  }

  @override
  void registerFunction(String name, LuaCallback callback) {
    if (_closed) {
      throw StateError('Lua state has been closed');
    }

    _ensureInitialized();

    if (!_wasmAvailable || _L == null) {
      throw StateError('Lua WASM module not available');
    }

    // Store the callback
    _callbacks[name] = callback;

    try {
      final module = _wasmModule;
      if (module == null) return;

      // Create JS wrapper function that will be called from the C bridge
      final jsCallback = (JSArray? argsArray) {
        try {
          // Convert JS array to Dart list
          final args = <dynamic>[];
          if (argsArray != null) {
            final length = (argsArray.getProperty('length'.toJS) as JSNumber?)?.toDartInt ?? 0;
            for (int i = 0; i < length; i++) {
              final jsValue = argsArray.getProperty(i.toString().toJS);
              if (jsValue is JSString) {
                args.add(jsValue.toDart);
              } else if (jsValue is JSNumber) {
                args.add(jsValue.toDartDouble);
              } else {
                args.add(jsValue.toString());
              }
            }
          }

          // Call the Dart callback
          final result = callback(args);

          // Convert result to JS
          if (result == null) return null;
          if (result is String) return result.toJS;
          if (result is num) return result.toJS;
          if (result is bool) return result.toJS;
          return result.toString().toJS;
        } catch (e) {
          if (kDebugMode) {
            print('Error in Dart callback: $e');
          }
          return null;
        }
      }.toJS;

      // Initialize global callback registry if it doesn't exist
      final window = globalContext;
      final registryKey = '_luaDartCallbacks'.toJS;

      var registry = window.getProperty(registryKey) as JSObject?;
      if (registry == null) {
        registry = JSObject();
        window.setProperty(registryKey, registry);
      }

      // Register the callback in the global registry
      registry.setProperty(name.toJS, jsCallback);

      // Call the C bridge function to register in Lua
      final ccall = module.getProperty('ccall'.toJS) as JSFunction?;
      if (ccall != null) {
        ccall.callAsFunction(
          null,
          'lua_register_dart_callback'.toJS,
          'number'.toJS,
          <JSAny?>['number'.toJS, 'string'.toJS].toJS,
          <JSAny?>[_L, name.toJS].toJS,
        );
      }

      if (kDebugMode) {
        print('✅ Registered WASM callback: $name');
      }

    } catch (e) {
      print('Failed to register callback $name: $e');
      rethrow;
    }
  }

  @override
  void close() {
    if (!_closed) {
      if (_L != null && _wasmModule != null) {
        try {
          final ccall = _wasmModule?.callMethod('ccall'.toJS) as JSFunction?;
          ccall?.callAsFunction(
            _wasmModule,
            'lua_close'.toJS,
            'null'.toJS,
            <JSAny?>[_L].toJS,
          );
        } catch (e) {
          // Ignore errors during cleanup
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
