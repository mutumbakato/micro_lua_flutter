// Export for native platforms (io)
export 'lua_state.dart' show LuaStateNative;

import 'lua_state.dart';
import 'lua_state_interface.dart';

/// Platform-specific Lua state for native platforms
class LuaState implements LuaStateInterface {
  final LuaStateNative _impl = LuaStateNative();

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
