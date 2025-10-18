# Quick Start Guide - micro_lua_flutter

Get started with Lua scripting in Flutter in 5 minutes!

## 1. Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  micro_lua_flutter: ^0.0.1
```

Run:
```bash
flutter pub get
```

## 2. Basic Execution

```dart
import 'package:micro_lua_flutter/micro_lua_flutter.dart';

// Execute Lua
final result = await MicroLua.execute('return 2 + 2');
print(result.value); // 4.0
```

## 3. Callbacks - Lua Calling Dart

```dart
final lua = MicroLua.createState();

// Register a Dart function
lua.registerFunction('hello', (args) {
  return 'Hello, ${args[0]}!';
});

// Call it from Lua
final result = await lua.doString('return hello("World")');
print(result.value); // "Hello, World!"

lua.dispose();
```

## 4. Common Patterns

### Calculator
```dart
final calc = await MicroLua.execute('return (10 + 20) * 3');
print(calc.value); // 90.0
```

### Variables
```dart
final lua = MicroLua.createState();
lua.setGlobal('x', 10);
await lua.doString('y = x * 2');
print(lua.getGlobal('y')); // 20.0
lua.dispose();
```

### Error Handling
```dart
final result = await MicroLua.execute('return 1 / 0');
if (result.error != null) {
  print('Error: ${result.error}');
} else {
  print('Result: ${result.value}');
}
```

## 5. Web Setup (Optional)

If deploying to web, add to `web/index.html`:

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

Build WASM (requires Emscripten):
```bash
./tool/build_wasm.sh
```

## That's It!

You're ready to use Lua in your Flutter app!

### Next Steps

- 📖 Read [README.md](README.md) for complete documentation
- 🎮 Run the example app: `cd example && flutter run`
- 💡 Check out the examples in README for more advanced usage

### Quick Tips

✅ **Always dispose** Lua states: `lua.dispose()`
✅ **Check for errors**: `if (result.error != null) { ... }`
✅ **Use callbacks** for bidirectional communication
✅ **Keep it simple** - Strings and numbers work best

Happy scripting! 🚀
