// Export for web platform
export 'lua_state_web_wasm.dart' show LuaStateWebWasm;

import 'lua_state_web_wasm.dart';
import 'lua_state_interface.dart';

/// Platform-specific Lua state for web
///
/// Uses WebAssembly-compiled Lua 5.4.7 for full functionality.
/// Requires lua.js and lua.wasm to be loaded in your web app.
class LuaState implements LuaStateInterface {
  final LuaStateWebWasm _impl = LuaStateWebWasm();

  @override
  Future<LuaResult> doString(String script) => _impl.doString(script);

  @override
  void setGlobal(String name, dynamic value) => _impl.setGlobal(name, value);

  @override
  dynamic getGlobal(String name) => _impl.getGlobal(name);

  @override
  void registerFunction(String name, LuaCallback callback) => _impl.registerFunction(name, callback);

  @override
  void close() => _impl.close();

  @override
  void dispose() => _impl.dispose();
}
