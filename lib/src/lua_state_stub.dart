import 'lua_state_interface.dart';

/// Stub implementation that throws an error
/// This should never be used - conditional imports will select the right implementation
class LuaState implements LuaStateInterface {
  LuaState() {
    throw UnsupportedError('Platform not supported. This is a stub implementation.');
  }

  @override
  Future<LuaResult> doString(String script) async {
    throw UnsupportedError('Platform not supported');
  }

  @override
  void setGlobal(String name, dynamic value) {
    throw UnsupportedError('Platform not supported');
  }

  @override
  dynamic getGlobal(String name) {
    throw UnsupportedError('Platform not supported');
  }

  @override
  void registerFunction(String name, LuaCallback callback) {
    throw UnsupportedError('Platform not supported');
  }

  @override
  void close() {
    throw UnsupportedError('Platform not supported');
  }

  @override
  void dispose() {
    throw UnsupportedError('Platform not supported');
  }
}
