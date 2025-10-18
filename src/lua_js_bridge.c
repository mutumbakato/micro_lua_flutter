/**
 * Lua to JavaScript Bridge for WebAssembly
 *
 * This file provides functions that allow Lua code running in WASM
 * to call JavaScript/Dart functions using Emscripten's EM_JS.
 */

#include <emscripten.h>
#include "src/lua.h"
#include "src/lauxlib.h"
#include "src/lualib.h"
#include <string.h>
#include <stdlib.h>

// Global callback registry stored in JavaScript
// Access via: window._luaDartCallbacks[callbackName]
EM_JS(char*, js_call_dart_callback, (const char* callback_name, int argc, const char** argv), {
    try {
        // Get the callback from the global registry
        if (typeof window._luaDartCallbacks === 'undefined') {
            console.error('Dart callback registry not initialized');
            return 0;
        }

        var name = UTF8ToString(callback_name);
        var callback = window._luaDartCallbacks[name];

        if (!callback) {
            console.error('Callback not found:', name);
            return 0;
        }

        // Convert arguments from C array to JS array
        var args = [];
        for (var i = 0; i < argc; i++) {
            var argPtr = getValue(argv + (i * 4), 'i32');
            var arg = UTF8ToString(argPtr);
            args.push(arg);
        }

        // Call the Dart callback via JS
        var result = callback(args);

        // Convert result to C string
        if (result === null || result === undefined) {
            return 0;
        }

        var resultStr = String(result);
        var lengthBytes = lengthBytesUTF8(resultStr) + 1;
        var resultPtr = _malloc(lengthBytes);
        stringToUTF8(resultStr, resultPtr, lengthBytes);
        return resultPtr;

    } catch (e) {
        console.error('Error in Dart callback:', e);
        return 0;
    }
});

/**
 * Lua C function dispatcher that calls Dart via JavaScript
 * This function is registered as a Lua C function using lua_pushcclosure
 */
static int lua_dart_callback_dispatcher(lua_State *L) {
    // Get callback name from upvalue
    const char *callback_name = lua_tostring(L, lua_upvalueindex(1));

    if (!callback_name) {
        return luaL_error(L, "callback name not found in upvalue");
    }

    // Get number of arguments
    int nargs = lua_gettop(L);

    // For now, support simple string arguments
    // TODO: Add support for numbers, booleans, tables
    const char **args = NULL;
    if (nargs > 0) {
        args = (const char**)malloc(sizeof(char*) * nargs);
        for (int i = 0; i < nargs; i++) {
            if (lua_isstring(L, i + 1)) {
                args[i] = lua_tostring(L, i + 1);
            } else if (lua_isnumber(L, i + 1)) {
                // Convert number to string for now
                static char num_buf[64];
                double num = lua_tonumber(L, i + 1);
                snprintf(num_buf, sizeof(num_buf), "%g", num);
                args[i] = num_buf;
            } else {
                args[i] = "";
            }
        }
    }

    // Call the Dart function via JavaScript
    char *result = js_call_dart_callback(callback_name, nargs, args);

    // Free the args array
    if (args) {
        free(args);
    }

    // Push result back to Lua
    if (result) {
        lua_pushstring(L, result);
        free(result);
        return 1; // One return value
    }

    return 0; // No return value
}

/**
 * Register a Dart callback that Lua can call
 * This function is exported and callable from JavaScript/Dart via ccall
 */
EMSCRIPTEN_KEEPALIVE
int lua_register_dart_callback(lua_State *L, const char *callback_name) {
    if (!L || !callback_name) {
        return -1;
    }

    // Push the callback name as an upvalue
    lua_pushstring(L, callback_name);

    // Push the dispatcher function with the name as upvalue
    lua_pushcclosure(L, lua_dart_callback_dispatcher, 1);

    // Set it as a global variable
    lua_setglobal(L, callback_name);

    return 0;
}
