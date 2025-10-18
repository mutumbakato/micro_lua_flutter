/// Flutter plugin for running Lua scripts on all platforms
///
/// This package provides Lua 5.4.7 scripting capabilities for Flutter apps
/// on all platforms including iOS, Android, macOS, Linux, Windows, and Web.
///
/// Usage:
/// ```dart
/// import 'package:micro_lua_flutter/micro_lua_flutter.dart';
///
/// final result = await MicroLua.execute('return "Hello from Lua!"');
/// print(result.value);
/// ```
library;

// Export common types
export 'src/lua_state_interface.dart' show LuaResult, LuaStateInterface;

// Import common types for internal use
import 'src/lua_state_interface.dart' show LuaResult;

// Conditional import for platform-specific implementation
import 'src/lua_state_stub.dart'
    if (dart.library.io) 'src/lua_state_io.dart'
    if (dart.library.html) 'src/lua_state_html.dart' show LuaState;

/// Main entry point for the Micro Lua package
class MicroLua {
  /// Create a new Lua state for executing scripts
  static LuaState createState() {
    return LuaState();
  }

  /// Execute a Lua script with a fresh state and return the result
  static Future<LuaResult> execute(String script) async {
    final state = LuaState();
    try {
      return await state.doString(script);
    } finally {
      state.dispose();
    }
  }
}

/// MicroLuaFlutter provides metadata about the plugin
class MicroLuaFlutter {
  MicroLuaFlutter._();

  static const String version = '0.0.1';
  static const String description = 'Flutter plugin for Lua 5.4.7 scripting';
}
