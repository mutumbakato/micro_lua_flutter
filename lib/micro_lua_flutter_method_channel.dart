import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'micro_lua_flutter_platform_interface.dart';

/// An implementation of [MicroLuaFlutterPlatform] that uses method channels.
class MethodChannelMicroLuaFlutter extends MicroLuaFlutterPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('micro_lua_flutter');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
