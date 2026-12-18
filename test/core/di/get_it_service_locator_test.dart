import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:starter/core/di/get_it_service_locator.dart';
import 'package:starter/core/di/service_locator.dart';

class _Closable {
  int closed = 0;

  void close() => closed++;
}

void main() {
  late ServiceLocator locator;

  setUp(() => locator = GetItServiceLocator(GetIt.asNewInstance()));

  tearDown(() => locator.reset());

  group('registerSingleton', () {
    test('builds eagerly and returns the same instance', () {
      var builds = 0;
      locator.registerSingleton<_Closable>(() {
        builds++;

        return _Closable();
      });

      expect(builds, 1);
      expect(locator<_Closable>(), same(locator.get<_Closable>()));
      expect(builds, 1);
    });

    test('lazy builds on first read only', () {
      var builds = 0;
      locator.registerSingleton<_Closable>(() {
        builds++;

        return _Closable();
      }, lazy: true);

      expect(builds, 0);
      expect(locator<_Closable>(), same(locator<_Closable>()));
      expect(builds, 1);
    });

    test('keeps instances with different names apart', () {
      locator
        ..registerSingleton<String>(() => 'default')
        ..registerSingleton<String>(() => 'other', instanceName: 'other');

      expect(locator<String>(), 'default');
      expect(locator<String>(instanceName: 'other'), 'other');
    });

    test('unregister runs the dispose passed at registration', () async {
      final closable = _Closable();
      locator.registerSingleton<_Closable>(
        () => closable,
        dispose: (instance) => instance.close(),
      );

      await locator.unregister<_Closable>();

      expect(closable.closed, 1);
      expect(locator.isRegistered<_Closable>(), isFalse);
    });

    test('reset runs the dispose of every singleton', () async {
      final eager = _Closable();
      final lazy = _Closable();
      locator
        ..registerSingleton<_Closable>(
          () => eager,
          dispose: (instance) => instance.close(),
        )
        ..registerSingleton<_Closable>(
          () => lazy,
          lazy: true,
          instanceName: 'lazy',
          dispose: (instance) => instance.close(),
        );
      locator<_Closable>(instanceName: 'lazy');

      await locator.reset();

      expect(eager.closed, 1);
      expect(lazy.closed, 1);
    });

    test('an unread lazy singleton is not built or disposed', () async {
      var builds = 0;
      locator.registerSingleton<_Closable>(
        () {
          builds++;

          return _Closable();
        },
        lazy: true,
        dispose: (instance) => instance.close(),
      );

      await locator.unregister<_Closable>();

      expect(builds, 0);
    });
  });

  test('registerFactory returns a new instance on every read', () {
    locator.registerFactory<_Closable>(_Closable.new);

    expect(locator<_Closable>(), isNot(same(locator<_Closable>())));
  });

  group('registerSingletonAsync', () {
    test(
      'allReady waits for an eager one, then it reads synchronously',
      () async {
        locator.registerSingletonAsync<String>(() async => 'ready');

        await locator.allReady();

        expect(locator<String>(), 'ready');
        expect(await locator.getAsync<String>(), 'ready');
      },
    );

    test('lazy starts on the first getAsync', () async {
      var builds = 0;
      locator.registerSingletonAsync<String>(() async {
        builds++;

        return 'lazy';
      }, lazy: true);

      expect(builds, 0);
      expect(await locator.getAsync<String>(), 'lazy');
      expect(await locator.getAsync<String>(), 'lazy');
      expect(builds, 1);
    });

    test('dependsOn starts after the dependency', () async {
      final order = <String>[];
      locator
        ..registerSingletonAsync<int>(() async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          order.add('int');

          return 1;
        })
        ..registerSingletonAsync<String>(() async {
          order.add('string');

          return 'after';
        }, dependsOn: [int]);

      await locator.allReady();

      expect(order, ['int', 'string']);
    });

    test('unregister runs the dispose', () async {
      final closable = _Closable();
      locator.registerSingletonAsync<_Closable>(
        () async => closable,
        dispose: (instance) => instance.close(),
      );
      await locator.allReady();

      await locator.unregister<_Closable>();

      expect(closable.closed, 1);
    });
  });

  group('unregisterIfRegistered', () {
    test('does nothing when nothing is registered', () async {
      await locator.unregisterIfRegistered<_Closable>();

      expect(locator.isRegistered<_Closable>(), isFalse);
    });

    test('removes only the named registration', () async {
      locator
        ..registerSingleton<String>(() => 'default')
        ..registerSingleton<String>(() => 'other', instanceName: 'other');

      await locator.unregisterIfRegistered<String>(instanceName: 'other');

      expect(locator.isRegistered<String>(), isTrue);
      expect(locator.isRegistered<String>(instanceName: 'other'), isFalse);
    });

    test('runs the dispose of what it removes', () async {
      final closable = _Closable();
      locator.registerSingleton<_Closable>(
        () => closable,
        dispose: (instance) => instance.close(),
      );

      await locator.unregisterIfRegistered<_Closable>();

      expect(closable.closed, 1);
    });
  });
}
