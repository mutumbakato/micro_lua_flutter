// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "micro_lua_flutter",
    platforms: [
        .macOS("10.15")
    ],
    products: [
        .library(name: "micro-lua-flutter", targets: ["micro_lua_flutter"])
    ],
    dependencies: [],
    targets: [
        // Lua C library target
        .target(
            name: "micro_lua",
            path: "../../../src/src",
            exclude: ["lua.c", "luac.c", "Makefile", "README"],
            sources: [
                "lapi.c", "lcode.c", "lctype.c", "ldebug.c", "ldo.c", "ldump.c",
                "lfunc.c", "lgc.c", "llex.c", "lmem.c", "lobject.c", "lopcodes.c",
                "lparser.c", "lstate.c", "lstring.c", "ltable.c", "ltm.c", "lundump.c",
                "lvm.c", "lzio.c", "lauxlib.c", "lbaselib.c", "lcorolib.c", "ldblib.c",
                "liolib.c", "lmathlib.c", "loadlib.c", "loslib.c", "lstrlib.c",
                "ltablib.c", "lutf8lib.c", "linit.c"
            ],
            publicHeadersPath: ".",
            cSettings: [
                .define("LUA_USE_MACOSX"),
                .unsafeFlags(["-Wno-deprecated-declarations", "-Wno-shorten-64-to-32"])
            ],
            linkerSettings: [
                .linkedLibrary("m")
            ]
        ),
        // Swift plugin target
        .target(
            name: "micro_lua_flutter",
            dependencies: ["micro_lua"],
            resources: [
                // If your plugin requires a privacy manifest, for example if it collects user
                // data, update the PrivacyInfo.xcprivacy file to describe your plugin's
                // privacy impact, and then uncomment these lines. For more information, see
                // https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
                // .process("PrivacyInfo.xcprivacy"),

                // If you have other resources that need to be bundled with your plugin, refer to
                // the following instructions to add them:
                // https://developer.apple.com/documentation/xcode/bundling-resources-with-a-swift-package
            ]
        )
    ]
)
