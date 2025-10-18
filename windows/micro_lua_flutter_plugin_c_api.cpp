#include "include/micro_lua_flutter/micro_lua_flutter_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "micro_lua_flutter_plugin.h"

void MicroLuaFlutterPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  micro_lua_flutter::MicroLuaFlutterPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
