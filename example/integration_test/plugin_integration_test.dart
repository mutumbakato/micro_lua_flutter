// This is a basic Flutter integration test.
//
// Since integration tests run in a full Flutter application, they can interact
// with the host side of a plugin implementation, unlike Dart unit tests.
//
// For more information about Flutter integration tests, please see
// https://flutter.dev/to/integration-testing


import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:micro_lua_flutter/micro_lua_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Lua execution test', (WidgetTester tester) async {
    // Test basic Lua script execution
    final result = await MicroLua.execute('return "Hello from Lua!"');
    expect(result.error, isNull);
    expect(result.value, equals('Hello from Lua!'));
  });

  testWidgets('Lua arithmetic test', (WidgetTester tester) async {
    // Test Lua arithmetic
    final result = await MicroLua.execute('return 2 + 2');
    expect(result.error, isNull);
    expect(result.value, equals(4.0));
  });

  testWidgets('Lua error handling test', (WidgetTester tester) async {
    // Test error handling with invalid Lua script
    final result = await MicroLua.execute('return invalid syntax here');
    expect(result.error, isNotNull);
  });

  testWidgets('Lua state creation test', (WidgetTester tester) async {
    // Test creating and using a Lua state
    final state = MicroLua.createState();
    final result = await state.doString('return "State test"');
    expect(result.error, isNull);
    expect(result.value, equals('State test'));
    state.dispose();
  });
}
