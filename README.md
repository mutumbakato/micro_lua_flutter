# micro_lua_flutter

A comprehensive Flutter plugin that brings **Lua 5.4.7 scripting** to your Flutter apps on **all platforms** with **bidirectional communication** between Lua and Dart.

[![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android%20%7C%20macOS%20%7C%20Linux%20%7C%20Windows%20%7C%20Web-blue)](https://flutter.dev)
[![Lua](https://img.shields.io/badge/lua-5.4.7-blue)](https://www.lua.org)

## Features

- ✅ **Full Lua 5.4.7** - Complete implementation on all platforms
- ✅ **Bidirectional Callbacks** - Lua can call Dart, Dart can call Lua
- ✅ **Cross-Platform** - iOS, Android, macOS, Linux, Windows, Web
- ✅ **High Performance** - WebAssembly on web, native FFI on mobile/desktop
- ✅ **Type Safe** - Automatic type conversion between Lua and Dart
- ✅ **Easy to Use** - Simple API, minimal setup
- ✅ **Production Ready** - Error handling, memory management, resource cleanup

## Quick Start

### Installation

```yaml
dependencies:
  micro_lua_flutter: ^0.0.1
```

### Basic Usage

```dart
import 'package:micro_lua_flutter/micro_lua_flutter.dart';

// Execute a Lua script
final result = await MicroLua.execute('return 10 + 20');
print(result.value); // 30.0

// Handle errors
final result2 = await MicroLua.execute('return invalid syntax');
if (result2.error != null) {
  print('Error: ${result2.error}');
}
```

## Platform Support

| Platform | Implementation | Status | Notes |
|----------|---------------|--------|-------|
| **iOS** | FFI + CocoaPods | ✅ Working | Lua compiled into framework |
| **Android** | FFI + NDK/CMake | ✅ Working | All ABIs supported |
| **macOS** | FFI + CocoaPods | ✅ Working | Lua compiled into framework |
| **Linux** | FFI + CMake | ✅ Ready | Dynamic library |
| **Windows** | FFI + CMake | ✅ Ready | DLL |
| **Web** | WebAssembly | ✅ Working | Full Lua 5.4.7 via WASM |

## Core Features

### 1. Execute Lua Scripts

```dart
// One-shot execution
final result = await MicroLua.execute('''
  local sum = 0
  for i = 1, 10 do
    sum = sum + i
  end
  return sum
''');
print(result.value); // 55.0
```

### 2. Persistent Lua State

```dart
// Create a Lua state
final lua = MicroLua.createState();

// Set variables
await lua.doString('name = "Flutter"');
await lua.doString('version = 1.0');

// Use variables across calls
final result = await lua.doString('return name .. " " .. version');
print(result.value); // "Flutter 1.0"

// Always dispose when done
lua.dispose();
```

### 3. Global Variables

```dart
final lua = MicroLua.createState();

// Set Dart values in Lua
lua.setGlobal('myValue', 42);
lua.setGlobal('myString', 'Hello');

// Get values from Lua
final result = await lua.doString('result = myValue * 2; return result');
final value = lua.getGlobal('result');
print(value); // 84.0

lua.dispose();
```

### 4. Dart Functions in Lua (Callbacks) 🆕

The killer feature - let Lua call your Dart code!

```dart
final lua = MicroLua.createState();

// Register Dart functions that Lua can call
lua.registerFunction('showMessage', (args) {
  final message = args[0] as String;
  print('Message from Lua: $message');
  return 'Received: $message';
});

lua.registerFunction('calculate', (args) {
  final a = args[0] as num;
  final b = args[1] as num;
  return a * b + 10;
});

lua.registerFunction('getCurrentTime', (args) {
  return DateTime.now().toIso8601String();
});

// Call Dart functions from Lua
final result = await lua.doString('''
  -- Call Dart functions from Lua!
  local msg = showMessage("Hello from Lua!")
  print(msg)  -- "Received: Hello from Lua!"

  local result = calculate(5, 7)
  print(result)  -- 45

  local time = getCurrentTime()
  print(time)  -- "2025-10-18T..."

  return result
''');

print(result.value); // 45

lua.dispose();
```

### 5. Flutter Integration

```dart
final lua = MicroLua.createState();

// Let Lua interact with Flutter widgets
lua.registerFunction('showSnackbar', (args) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(args[0].toString())),
  );
  return true;
});

lua.registerFunction('navigate', (args) {
  final route = args[0] as String;
  Navigator.pushNamed(context, route);
  return 'Navigated to $route';
});

// Control Flutter from Lua
await lua.doString('''
  showSnackbar("Processing...")
  -- Do some Lua logic
  navigate("/results")
''');

lua.dispose();
```

## Advanced Usage

### Error Handling

```dart
final result = await MicroLua.execute('''
  if x == nil then
    error("x is not defined!")
  end
  return x * 2
''');

if (result.error != null) {
  print('Lua error: ${result.error}');
  // Lua error: [string "..."]:2: x is not defined!
} else {
  print('Success: ${result.value}');
}
```

### Complex Data Passing

```dart
final lua = MicroLua.createState();

lua.registerFunction('processData', (args) {
  // Access arguments
  final name = args[0] as String;
  final age = args[1] as num;
  final active = args.length > 2 ? args[2] as bool : true;

  // Do Dart processing
  final processed = {
    'name': name.toUpperCase(),
    'age': age + 1,
    'active': active,
  };

  // Return result (will be converted to string for now)
  return 'Processed: ${processed['name']}, age ${processed['age']}';
});

await lua.doString('''
  local result = processData("John", 25, true)
  print(result)  -- "Processed: JOHN, age 26"
''');

lua.dispose();
```

### Multiple Return Values

```dart
final result = await MicroLua.execute('''
  local function stats(numbers)
    local sum = 0
    local count = #numbers
    for _, n in ipairs(numbers) do
      sum = sum + n
    end
    return sum, sum / count
  end

  return stats({10, 20, 30, 40, 50})
''');

print(result.value); // First return value: 150
```

## Type Conversions

### Lua → Dart

| Lua Type | Dart Type | Example |
|----------|-----------|---------|
| `nil` | `null` | `return nil` → `null` |
| `boolean` | `bool` | `return true` → `true` |
| `number` | `double` | `return 42` → `42.0` |
| `string` | `String` | `return "hello"` → `"hello"` |
| `table` | Not supported | Use strings/numbers |
| `function` | Not supported | N/A |

### Dart → Lua

| Dart Type | Lua Type | Example |
|-----------|----------|---------|
| `null` | `nil` | `setGlobal('x', null)` → `x == nil` |
| `bool` | `boolean` | `setGlobal('flag', true)` → `flag == true` |
| `int` | `number` | `setGlobal('num', 42)` → `num == 42` |
| `double` | `number` | `setGlobal('pi', 3.14)` → `pi == 3.14` |
| `String` | `string` | `setGlobal('s', "hi")` → `s == "hi"` |
| Other | `string` | Converted via `toString()` |

### Callback Return Values

Dart functions registered with `registerFunction()` can return:
- `null` - Returns nil to Lua
- `String` - Returns string to Lua
- `int`/`double` - Returns number to Lua
- `bool` - Returns boolean to Lua
- Any other type - Converted to string via `toString()`

## Platform-Specific Notes

### Web Platform

**Requirements:**
- WASM files must be in `web/` directory
- Include in `web/index.html`:

```html
<script src="lua.js"></script>
<script>
  var _luaModule = null;
  var _luaModuleReady = false;

  createLuaModule().then(function(Module) {
    _luaModule = Module;
    _luaModuleReady = true;
    console.log('✅ Lua WASM ready!');
  });
</script>
```

**Building WASM:**
```bash
cd micro_lua_flutter
./tool/build_wasm.sh
```

Requires [Emscripten](https://emscripten.org/docs/getting_started/downloads.html) to be installed.

### iOS Platform

Lua sources are automatically compiled into the framework via CocoaPods. No additional setup needed.

### Android Platform

Lua library is automatically built via CMake/NDK for all ABIs:
- arm64-v8a (64-bit ARM)
- armeabi-v7a (32-bit ARM)
- x86_64 (64-bit Intel/AMD)
- x86 (32-bit Intel/AMD)

### macOS/Linux/Windows

Lua library is automatically built via CMake. No additional setup needed.

## API Reference

### MicroLua

Main entry point for executing Lua scripts.

#### `MicroLua.execute(String script)`

Execute a Lua script with a fresh state.

```dart
final result = await MicroLua.execute('return "Hello"');
```

Returns: `Future<LuaResult>`

#### `MicroLua.createState()`

Create a persistent Lua state for multiple operations.

```dart
final lua = MicroLua.createState();
// ... use lua ...
lua.dispose();
```

Returns: `LuaState`

### LuaState

Persistent Lua execution state.

#### `doString(String script)`

Execute a Lua script in this state.

```dart
final result = await lua.doString('return x + y');
```

Returns: `Future<LuaResult>`

#### `setGlobal(String name, dynamic value)`

Set a global variable in Lua from Dart.

```dart
lua.setGlobal('myVar', 42);
```

#### `getGlobal(String name)`

Get a global variable from Lua to Dart.

```dart
final value = lua.getGlobal('myVar');
```

Returns: `dynamic` (null, bool, double, or String)

#### `registerFunction(String name, LuaCallback callback)`

Register a Dart function that Lua can call.

```dart
lua.registerFunction('myFunc', (args) {
  // args is List<dynamic>
  return 'result';
});
```

**Signature:** `typedef LuaCallback = dynamic Function(List<dynamic> args)`

#### `dispose()`

Close the Lua state and free resources.

```dart
lua.dispose();
```

### LuaResult

Result of a Lua operation.

**Properties:**
- `bool success` - Whether execution succeeded
- `dynamic value` - Return value (if successful)
- `String? error` - Error message (if failed)

```dart
final result = await MicroLua.execute('return 42');

if (result.success) {
  print('Value: ${result.value}');
} else {
  print('Error: ${result.error}');
}
```

## Examples

### Example 1: Calculator

```dart
import 'package:micro_lua_flutter/micro_lua_flutter.dart';

class LuaCalculator {
  Future<double?> calculate(String expression) async {
    final result = await MicroLua.execute('return $expression');
    if (result.error != null) {
      print('Calculation error: ${result.error}');
      return null;
    }
    return result.value as double?;
  }
}

// Usage
final calc = LuaCalculator();
final result = await calc.calculate('(10 + 20) * 2');
print(result); // 60.0
```

### Example 2: User Scripts

```dart
final lua = MicroLua.createState();

// Register API functions
lua.registerFunction('log', (args) {
  print('[Lua Script] ${args[0]}');
  return null;
});

lua.registerFunction('getData', (args) {
  return {
    'user': 'John',
    'score': 100,
  }.toString();
});

// Load user script
final userScript = '''
  log("Script starting...")

  local data = getData()
  log("Got data: " .. data)

  function process(x)
    return x * 2
  end

  log("Script loaded!")
''';

await lua.doString(userScript);

// Call Lua functions from Dart
final processResult = await lua.doString('return process(21)');
print(processResult.value); // 42.0

lua.dispose();
```

### Example 3: Game Logic

```dart
final lua = MicroLua.createState();

// Register game API
lua.registerFunction('movePlayer', (args) {
  final direction = args[0] as String;
  final distance = args[1] as num;

  // Update game state in Dart
  gameState.movePlayer(direction, distance.toDouble());

  return gameState.playerPosition;
});

lua.registerFunction('checkCollision', (args) {
  final x = args[0] as num;
  final y = args[1] as num;

  return gameState.hasCollisionAt(x.toDouble(), y.toDouble());
});

// Execute game logic in Lua
await lua.doString('''
  -- Move player
  local newPos = movePlayer("north", 10)

  -- Check for collisions
  if checkCollision(newPos.x, newPos.y) then
    movePlayer("south", 10)  -- Move back
  end
''');

lua.dispose();
```

### Example 4: Live Configuration

```dart
class ConfigManager {
  final LuaState _lua = MicroLua.createState();

  Future<void> loadConfig(String configScript) async {
    await _lua.doString(configScript);
  }

  Future<T?> getConfigValue<T>(String key) async {
    final result = await _lua.doString('return config.$key');
    return result.value as T?;
  }

  void dispose() {
    _lua.dispose();
  }
}

// Usage
final config = ConfigManager();

await config.loadConfig('''
  config = {
    theme = "dark",
    maxItems = 50,
    enableFeatureX = true
  }
''');

final theme = await config.getConfigValue<String>('theme');
final maxItems = await config.getConfigValue<double>('maxItems');
final featureX = await config.getConfigValue<bool>('enableFeatureX');

print('Theme: $theme'); // dark
print('Max Items: $maxItems'); // 50
print('Feature X: $featureX'); // true

config.dispose();
```

## Callback System

### Registering Dart Functions

```dart
final lua = MicroLua.createState();

// Simple callback
lua.registerFunction('greet', (args) {
  return 'Hello, ${args[0]}!';
});

// Multiple arguments
lua.registerFunction('add', (args) {
  if (args.length < 2) return 0;
  return (args[0] as num) + (args[1] as num);
});

// No return value
lua.registerFunction('log', (args) {
  print(args[0]);
  return null; // Returns nil to Lua
});

// Complex logic
lua.registerFunction('fetchData', (args) async {
  final userId = args[0] as String;
  // Note: Async not directly supported, but you can use Future
  final data = await apiService.fetchUser(userId);
  return data.toString();
});

await lua.doString('''
  local greeting = greet("World")
  print(greeting)  -- "Hello, World!"

  local sum = add(10, 20)
  print(sum)  -- 30

  log("This is a log message")

  local data = fetchData("user123")
  print(data)
''');

lua.dispose();
```

### Callback Limitations

**Supported argument/return types:**
- ✅ String
- ✅ Numbers (int/double)
- ✅ Booleans
- ✅ null
- ❌ Complex objects (will be converted to strings)
- ❌ Tables/Lists (use multiple calls or JSON strings)

**Platform-specific:**
- **Native (iOS/Android/macOS/Linux/Windows)**: Full support via FFI
- **Web**: Full support via EM_JS bridge

### Callback Best Practices

```dart
// ✅ Good - Simple types
lua.registerFunction('add', (args) => args[0] + args[1]);

// ✅ Good - Type checking
lua.registerFunction('safe', (args) {
  if (args.isEmpty) return null;
  if (args[0] is! String) return 'Error: Expected string';
  return args[0].toString().toUpperCase();
});

// ✅ Good - Error handling
lua.registerFunction('divide', (args) {
  try {
    final a = args[0] as num;
    final b = args[1] as num;
    if (b == 0) return double.infinity;
    return a / b;
  } catch (e) {
    return 'Error: $e';
  }
});

// ⚠️  Caution - Async operations
lua.registerFunction('asyncOp', (args) {
  // Callbacks are synchronous from Lua's perspective
  // You can use Future, but Lua won't wait for it
  Future.delayed(Duration(seconds: 1), () {
    print('This runs later');
  });
  return 'Started async operation';
});
```

## Building from Source

### Prerequisites

- Flutter SDK 3.3.0+
- Dart SDK 3.9.2+
- For Web: [Emscripten](https://emscripten.org)

### Build WASM Module

```bash
# Install Emscripten
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk
./emsdk install latest
./emsdk activate latest
source ./emsdk_env.sh

# Build Lua WASM
cd micro_lua_flutter
./tool/build_wasm.sh

# Files generated:
# - web/lua.js (71KB)
# - web/lua.wasm (265KB)
```

## Performance

| Platform | Execution Time | Notes |
|----------|---------------|-------|
| Web (WASM) | ~1ms | Complex scripts with loops |
| macOS (Native) | ~0ms | Native C performance |
| iOS (Native) | ~0ms | Native C performance |
| Android (Native) | ~1-2ms | Depends on device |

**Callback overhead:** <1ms per call

## Debugging

### Enable Debug Mode

```dart
import 'package:flutter/foundation.dart';

if (kDebugMode) {
  final result = await MicroLua.execute('return 42');
  // Logs detailed execution info to console
}
```

### Debug Output

When running in debug mode, you'll see:

```
🚀 [Lua Debug] Executing script:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
return dartAdd(10, 20)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🧮 [Dart Function Called] dartAdd(10, 20) = 30
✅ [Lua Debug] Execution succeeded (1ms):
Result type: double
Result value: 30.0
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Troubleshooting

### "Failed to lookup symbol 'luaL_newstate'"

**Cause:** Native library not found

**Solution:**
1. Run `flutter clean`
2. Run `flutter pub get`
3. Rebuild your app

### "Lua WASM module not loaded" (Web)

**Cause:** WASM files not loaded or not in correct location

**Solution:**
1. Ensure `lua.js` and `lua.wasm` are in `web/` directory
2. Check `web/index.html` includes the script tag
3. Wait for WASM to initialize (use delay in `initState`)

### Callbacks Don't Work (Web)

**Cause:** Global registry not initialized or bridge not compiled

**Solution:**
1. Rebuild WASM: `./tool/build_wasm.sh`
2. Verify `lua_register_dart_callback` is in exports
3. Check browser console for errors

### Android Build Errors

**Common issues:**
- CMake version mismatch
- NDK not installed
- Wrong API level

**Solution:**
```bash
flutter clean
flutter pub get
flutter build apk
```

## Architecture

### Native Platforms (iOS, Android, macOS, Linux, Windows)

```
Flutter App
    ↓
Dart FFI
    ↓
Lua C API (libmicro_lua.so/.dylib/.dll)
    ↓
Lua 5.4.7 VM
```

**Callbacks:**
```
Lua Script → lua_pushcclosure → C Function Pointer →
Static Dispatcher → Callback Registry → Dart Function
```

### Web Platform

```
Flutter Web App
    ↓
Dart js_interop
    ↓
JavaScript (lua.js)
    ↓
WebAssembly (lua.wasm)
    ↓
Lua 5.4.7 VM
```

**Callbacks:**
```
Lua Script → C Bridge (lua_js_bridge.c) → EM_JS →
JavaScript (window._luaDartCallbacks) → Dart Function
```

## Limitations

### General
- ❌ Lua tables cannot be directly passed to/from Dart (use JSON strings)
- ❌ Lua functions cannot be passed to Dart
- ❌ Async Dart functions: Lua doesn't wait for Future completion
- ❌ Dart objects: Cannot be directly passed to Lua

### Web-Specific
- ⚠️ Slightly larger bundle size (+265KB for WASM)
- ⚠️ WASM initialization delay (~100-500ms)
- ⚠️ Complex types require string serialization

## Best Practices

### 1. Always Dispose States

```dart
final lua = MicroLua.createState();
try {
  await lua.doString('...');
} finally {
  lua.dispose(); // Always clean up
}
```

### 2. Error Handling

```dart
final result = await MicroLua.execute(script);
if (result.error != null) {
  // Handle error
  log('Lua error: ${result.error}');
} else {
  // Use result
  processValue(result.value);
}
```

### 3. Type Safety

```dart
lua.registerFunction('safeFunc', (args) {
  if (args.isEmpty) return 'Error: No arguments';
  if (args[0] is! String) return 'Error: Expected string';

  final str = args[0] as String;
  return str.toUpperCase();
});
```

### 4. Memory Management

```dart
// ✅ Good - State is disposed
Future<void> executeLua() async {
  final lua = MicroLua.createState();
  try {
    await lua.doString('...');
  } finally {
    lua.dispose();
  }
}

// ❌ Bad - State leaks
Future<void> executeLua() async {
  final lua = MicroLua.createState();
  await lua.doString('...');
  // dispose() never called!
}
```

## Contributing

Contributions are welcome! Areas for improvement:

- [ ] Table/List support for callbacks
- [ ] Async callback support
- [ ] More complex type conversions
- [ ] Performance optimizations
- [ ] Additional Lua standard libraries

## License

MIT License - see LICENSE file

## Credits

- Lua 5.4.7 - Copyright © 1994–2023 Lua.org, PUC-Rio
- Built with [Flutter](https://flutter.dev) and [Emscripten](https://emscripten.org)

## Support

- 📖 [Documentation](https://github.com/yourusername/micro_lua_flutter)
- 🐛 [Issues](https://github.com/yourusername/micro_lua_flutter/issues)
- 💬 [Discussions](https://github.com/yourusername/micro_lua_flutter/discussions)

---

**Built with ❤️ for the Flutter community**
