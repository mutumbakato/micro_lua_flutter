#
# Flutter plugin podspec for micro_lua_flutter
#
Pod::Spec.new do |s|
  s.name             = 'micro_lua_flutter'
  s.version          = '0.0.1'
  s.summary          = 'Flutter plugin for running Lua scripts'
  s.description      = <<-DESC
Flutter plugin that provides Lua 5.4.7 scripting capabilities for iOS apps.
                       DESC
  s.homepage         = 'https://github.com/yourusername/micro_lua_flutter'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Name' => 'email@example.com' }

  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*', 'lua_src/src/*.{c,h}'
  s.exclude_files    = 'lua_src/src/lua.c', 'lua_src/src/luac.c'
  s.public_header_files = 'lua_src/src/lua.h', 'lua_src/src/lualib.h', 'lua_src/src/lauxlib.h'

  s.dependency 'Flutter'
  s.platform = :ios, '12.0'
  s.libraries = 'm'

  s.compiler_flags = '-DLUA_USE_IOS'
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'GCC_PREPROCESSOR_DEFINITIONS' => 'LUA_USE_IOS=1',
    'HEADER_SEARCH_PATHS' => '"$(PODS_TARGET_SRCROOT)/lua_src/src"',
    'WARNING_CFLAGS' => '-Wno-deprecated-declarations -Wno-shorten-64-to-32'
  }
  s.swift_version = '5.0'
end
