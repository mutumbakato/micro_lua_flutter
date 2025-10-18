/// Callback function type for Dart functions called from Lua
///
/// Takes a list of arguments from Lua and returns a value back to Lua.
/// Return null if the function doesn't return a value.
typedef LuaCallback = dynamic Function(List<dynamic> args);

/// Abstract interface for Lua state implementations
abstract class LuaStateInterface {
  /// Execute a Lua script
  Future<LuaResult> doString(String script);

  /// Set a global variable in Lua
  void setGlobal(String name, dynamic value);

  /// Get a global variable from Lua
  dynamic getGlobal(String name);

  /// Register a Dart function that Lua can call
  ///
  /// Example:
  /// ```dart
  /// lua.registerFunction('greet', (args) {
  ///   final name = args[0] as String;
  ///   print('Hello, $name!');
  ///   return 'Greeted $name';
  /// });
  ///
  /// await lua.doString('result = greet("World")');
  /// ```
  void registerFunction(String name, LuaCallback callback);

  /// Close the Lua state and free resources
  void close();

  /// Dispose of resources
  void dispose();
}

/// Result of a Lua operation
class LuaResult {
  final bool success;
  final dynamic value;
  final String? error;

  LuaResult.success(this.value)
      : success = true,
        error = null;

  LuaResult.error(this.error)
      : success = false,
        value = null;

  @override
  String toString() {
    if (success) {
      return 'LuaResult.success($value)';
    } else {
      return 'LuaResult.error($error)';
    }
  }
}
