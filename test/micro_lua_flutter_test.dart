import 'package:flutter_test/flutter_test.dart';
import 'package:micro_lua_flutter/micro_lua_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MicroLuaFlutter', () {
    test('version and description are defined', () {
      expect(MicroLuaFlutter.version, isNotEmpty);
      expect(MicroLuaFlutter.description, isNotEmpty);
    });
  });

  group('MicroLua', () {
    test('execute simple Lua script', () async {
      final result = await MicroLua.execute('return "Hello, Lua!"');
      expect(result.error, isNull);
      expect(result.value, equals('Hello, Lua!'));
    });

    test('execute arithmetic operations', () async {
      final result = await MicroLua.execute('return 10 + 5');
      expect(result.error, isNull);
      expect(result.value, equals(15.0));
    });

    test('execute string concatenation', () async {
      final result = await MicroLua.execute('return "Hello " .. "World"');
      expect(result.error, isNull);
      expect(result.value, equals('Hello World'));
    });

    test('handle syntax errors', () async {
      final result = await MicroLua.execute('return invalid syntax');
      expect(result.error, isNotNull);
    });

    test('handle nil return', () async {
      final result = await MicroLua.execute('return nil');
      expect(result.error, isNull);
      expect(result.value, isNull);
    });

    test('createState and dispose', () async {
      final state = MicroLua.createState();
      expect(state, isNotNull);

      final result = await state.doString('return "State test"');
      expect(result.error, isNull);
      expect(result.value, equals('State test'));

      state.dispose();
    });

    test('multiple statements in Lua state', () async {
      final state = MicroLua.createState();

      // Set a variable
      await state.doString('x = 42');

      // Use the variable
      final result = await state.doString('return x * 2');
      expect(result.error, isNull);
      expect(result.value, equals(84.0));

      state.dispose();
    });
  });
}
