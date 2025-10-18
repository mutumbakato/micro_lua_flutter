import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'micro_lua_flutter_method_channel.dart';

/// The interface that implementations of micro_lua_flutter must implement.
abstract class MicroLuaFlutterPlatform extends PlatformInterface {
  /// Constructs a MicroLuaFlutterPlatform.
  MicroLuaFlutterPlatform() : super(token: _token);

  static final Object _token = Object();

  static MicroLuaFlutterPlatform _instance = MethodChannelMicroLuaFlutter();

  /// The default instance of [MicroLuaFlutterPlatform] to use.
  static MicroLuaFlutterPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [MicroLuaFlutterPlatform] when
  /// they register themselves.
  static set instance(MicroLuaFlutterPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('getPlatformVersion() has not been implemented.');
  }
}
