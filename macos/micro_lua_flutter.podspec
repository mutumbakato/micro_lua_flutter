#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint micro_lua_flutter.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'micro_lua_flutter'
  s.version          = '0.0.1'
  s.summary          = 'A new Flutter plugin project.'
  s.description      = <<-DESC
A new Flutter plugin project.
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }

  s.source           = { :path => '.' }

  # Swift plugin code and Lua C sources
  s.source_files = [
    'micro_lua_flutter/Sources/micro_lua_flutter/**/*.swift',
    'lua_src/src/*.{c,h}'
  ]
  s.exclude_files = [
    'lua_src/src/lua.c',
    'lua_src/src/luac.c'
  ]

  # Make Lua headers accessible
  s.public_header_files = [
    'lua_src/src/lua.h',
    'lua_src/src/lualib.h',
    'lua_src/src/lauxlib.h'
  ]

  # Compiler settings for Lua
  s.compiler_flags = '-DLUA_USE_MACOSX'
  s.xcconfig = {
    'GCC_PREPROCESSOR_DEFINITIONS' => 'LUA_USE_MACOSX=1',
    'HEADER_SEARCH_PATHS' => '"$(PODS_TARGET_SRCROOT)/lua_src/src"',
    'WARNING_CFLAGS' => '-Wno-deprecated-declarations -Wno-shorten-64-to-32'
  }

  # If your plugin requires a privacy manifest, for example if it collects user
  # data, update the PrivacyInfo.xcprivacy file to describe your plugin's
  # privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'micro_lua_flutter_privacy' => ['micro_lua_flutter/Sources/micro_lua_flutter/PrivacyInfo.xcprivacy']}

  s.dependency 'FlutterMacOS'

  s.platform = :osx, '10.11'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
  s.library = 'm'
end
