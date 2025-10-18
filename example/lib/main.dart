import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import 'package:micro_lua_flutter/micro_lua_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _luaResult = 'Not executed yet';
  bool _hasError = false;
  final TextEditingController _scriptController = TextEditingController(
    text: 'return "Hello from Lua!"',
  );

  @override
  void initState() {
    super.initState();
    _runInitialScript();
  }

  @override
  void dispose() {
    _scriptController.dispose();
    super.dispose();
  }

  Future<void> _runInitialScript() async {
    // Wait a bit for WASM to initialize on web
    if (kIsWeb) {
      await Future.delayed(const Duration(milliseconds: 500));
    }
    await _executeLuaScript();
  }

  Future<void> _executeLuaScript() async {
    String result;
    bool hasError = false;

    try {
      if (kDebugMode) {
        print('🚀 [Lua Debug] Executing script:');
        print('━' * 50);
        print(_scriptController.text);
        print('━' * 50);
      }

      final stopwatch = Stopwatch()..start();

      // Create a Lua state to register custom functions
      final lua = MicroLua.createState();

      try {
        // Register Dart functions that Lua can call
        try {
          lua.registerFunction('dartPrint', (args) {
            final message = args.isNotEmpty ? args[0].toString() : '';
            if (kDebugMode) {
              print('📢 [Dart Function Called] dartPrint: $message');
            }
            return 'Printed: $message';
          });

          lua.registerFunction('dartAdd', (args) {
            if (args.length < 2) return 0;
            final a = (args[0] is num) ? args[0] as num : 0;
            final b = (args[1] is num) ? args[1] as num : 0;
            final sum = a + b;
            if (kDebugMode) {
              print('🧮 [Dart Function Called] dartAdd($a, $b) = $sum');
            }
            return sum;
          });

          lua.registerFunction('dartGetMessage', (args) {
            final msg = 'Hello from Dart! Time: ${DateTime.now()}';
            if (kDebugMode) {
              print('💬 [Dart Function Called] dartGetMessage() = $msg');
            }
            return msg;
          });
        } catch (e) {
          // Callbacks not supported on this platform, continue anyway
          if (kDebugMode) {
            print('⚠️  Callback registration not supported: $e');
          }
        }

        // Execute the script
        final luaResult = await lua.doString(_scriptController.text);
        stopwatch.stop();

        if (luaResult.error != null) {
          hasError = true;
          result = '❌ Error: ${luaResult.error}';

          if (kDebugMode) {
            print('❌ [Lua Debug] Execution failed (${stopwatch.elapsedMilliseconds}ms):');
            print('Error: ${luaResult.error}');
            print('━' * 50);
          }
        } else {
          result = '✅ Result: ${luaResult.value}';

          if (kDebugMode) {
            print('✅ [Lua Debug] Execution succeeded (${stopwatch.elapsedMilliseconds}ms):');
            print('Result type: ${luaResult.value.runtimeType}');
            print('Result value: ${luaResult.value}');
            print('━' * 50);
          }
        }
      } finally {
        lua.dispose();
      }
    } catch (e, stackTrace) {
      hasError = true;
      result = '💥 Exception: $e';

      if (kDebugMode) {
        print('💥 [Lua Debug] Exception caught:');
        print('Exception: $e');
        print('Stack trace:');
        print(stackTrace);
        print('━' * 50);
      }
    }

    if (!mounted) return;

    setState(() {
      _luaResult = result;
      _hasError = hasError;
    });
  }

  Widget _buildQuickTestButton(String label, String script) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: const TextStyle(fontSize: 12),
      ),
      onPressed: () {
        setState(() {
          _scriptController.text = script;
        });
        _executeLuaScript();
      },
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('MicroLua Flutter Example'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Enter Lua Script:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _scriptController,
                maxLines: 5,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'return "Hello from Lua!"',
                ),
              ),
              const SizedBox(height: 8),
              if (kDebugMode)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildQuickTestButton('Valid: Hello', 'return "Hello from Lua!"'),
                    _buildQuickTestButton('Valid: Math', 'return 10 + 20'),
                    _buildQuickTestButton('Call Dart Print', 'return dartPrint("Hello from Lua!")'),
                    _buildQuickTestButton('Call Dart Add', 'return dartAdd(10, 20)'),
                    _buildQuickTestButton('Call Dart Message', 'return dartGetMessage()'),
                    _buildQuickTestButton('Error: Syntax', 'return invalid syntax'),
                  ],
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _executeLuaScript,
                child: const Text('Execute Lua Script'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Result:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _hasError ? Colors.red : Colors.grey,
                    width: _hasError ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  color: _hasError ? Colors.red[50] : Colors.grey[100],
                ),
                child: SelectableText(
                  _luaResult,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: _hasError ? Colors.red[900] : Colors.black,
                  ),
                ),
              ),
              if (kDebugMode && _hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    '💡 Tip: Check the debug console for detailed error logs',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange[700],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
