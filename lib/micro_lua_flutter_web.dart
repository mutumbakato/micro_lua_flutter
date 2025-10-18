import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:micro_lua_flutter/micro_lua_flutter_platform_interface.dart';

/// Web implementation of the MicroLuaFlutter plugin.
///
/// This implementation uses the integrated Lua WASM support.
class MicroLuaFlutterWeb extends MicroLuaFlutterPlatform {
  /// Constructs a MicroLuaFlutterWeb
  MicroLuaFlutterWeb();

  /// Registers this class as the default instance of [MicroLuaFlutterPlatform].
  static void registerWith(Registrar registrar) {
    MicroLuaFlutterPlatform.instance = MicroLuaFlutterWeb();
  }

  @override
  Future<String?> getPlatformVersion() async {
    return 'Web';
  }
}
