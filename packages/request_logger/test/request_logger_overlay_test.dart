import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/data/request_log_response.dart';
import 'package:request_logger/overlay/request_logger_draggable_pill.dart';
import 'package:request_logger/screen/request_log_list_screen.dart';
import 'package:request_logger/store/in_memory_request_log_store.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';

const _screen = Key('screen');
const _view = Size(400, 800);
const _statusBar = 20.0;
const _homeIndicator = 30.0;

final _pill = find.byType(RequestLoggerDraggablePill);
final _face = find.descendant(of: _pill, matching: find.byType(AppTapArea));

RequestLogEntry _failedEntry(int id) => RequestLogEntry(
  id: id,
  startedAt: DateTime(2026),
  request: RequestLogRequest(
    method: 'GET',
    uri: Uri.parse('https://api.test/tasks'),
  ),
  response: RequestLogResponse(receivedAt: DateTime(2026), statusCode: 500),
  duration: const Duration(milliseconds: 5),
);

void main() {
  late RequestLogger logger;
  late GlobalKey<NavigatorState> navigatorKey;
  late int screenTaps;

  setUp(() {
    logger = RequestLogger(store: InMemoryRequestLogStore());
    navigatorKey = GlobalKey<NavigatorState>();
    screenTaps = 0;
  });

  tearDown(() => logger.overlay.dismiss());

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view
      ..physicalSize = _view
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(
        top: _statusBar,
        bottom: _homeIndicator,
      );
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ThemeProvider(
        child: MaterialApp(
          navigatorKey: navigatorKey,
          locale: const Locale('en'),
          localizationsDelegates: const [
            UikitLocalizer.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: UikitLocalizer.delegate.supportedLocales,
          home: Scaffold(
            body: Listener(
              key: _screen,
              behavior: HitTestBehavior.opaque,
              onPointerUp: (_) => screenTaps++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> showPill(WidgetTester tester) async {
    await pumpScreen(tester);
    logger.overlay.show(
      tester.element(find.byKey(_screen)),
      navigatorKey: navigatorKey,
    );
    await tester.pump();
  }

  group('show and dismiss', () {
    testWidgets('show inserts one pill and isShown turns true', (tester) async {
      await showPill(tester);

      expect(_pill, findsOneWidget);
      expect(logger.overlay.isShown, isTrue);
    });

    testWidgets('a second show adds no second pill', (tester) async {
      await showPill(tester);

      logger.overlay.show(
        tester.element(find.byKey(_screen)),
        navigatorKey: navigatorKey,
      );
      await tester.pump();

      expect(_pill, findsOneWidget);
    });

    testWidgets('dismiss removes the pill and a later show brings it back', (
      tester,
    ) async {
      await showPill(tester);

      logger.overlay.dismiss();
      await tester.pump();

      expect(_pill, findsNothing);
      expect(logger.overlay.isShown, isFalse);

      logger.overlay.show(
        tester.element(find.byKey(_screen)),
        navigatorKey: navigatorKey,
      );
      await tester.pump();

      expect(_pill, findsOneWidget);
    });

    testWidgets('isShown is false once the host overlay is gone', (
      tester,
    ) async {
      await showPill(tester);

      await tester.pumpWidget(const SizedBox.shrink());

      expect(logger.overlay.isShown, isFalse);
    });

    testWidgets('the pill stays above a route pushed after it', (tester) async {
      await showPill(tester);

      unawaited(
        navigatorKey.currentState?.push(
          MaterialPageRoute<void>(builder: (_) => const Text('next screen')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('next screen'), findsOneWidget);
      expect(_face.hitTestable(), findsOneWidget);
    });
  });

  group('drag', () {
    testWidgets('starts at the top right, below the status bar', (
      tester,
    ) async {
      await showPill(tester);

      expect(
        tester.getTopRight(_face),
        const Offset(
          400 - RequestLoggerDraggablePill.initialRightInset,
          _statusBar,
        ),
      );
    });

    testWidgets('a drag moves the pill by the drag', (tester) async {
      await showPill(tester);
      final start = tester.getTopLeft(_face);

      await tester.drag(_face, const Offset(-50, 100));
      await tester.pump();

      expect(tester.getTopLeft(_face), start + const Offset(-50, 100));
    });

    testWidgets('the pill stops at every edge of the safe area', (
      tester,
    ) async {
      await showPill(tester);

      await tester.drag(_face, const Offset(-1000, -1000));
      await tester.pump();

      expect(tester.getTopLeft(_face), const Offset(0, _statusBar));

      await tester.drag(_face, const Offset(1000, 2000));
      await tester.pump();

      expect(
        tester.getBottomRight(_face),
        Offset(_view.width, _view.height - _homeIndicator),
      );
    });

    testWidgets('a pill parked at an edge moves back at once', (tester) async {
      await showPill(tester);
      await tester.drag(_face, const Offset(1000, 0));
      await tester.pump();
      final parked = tester.getTopLeft(_face);

      await tester.drag(_face, const Offset(-40, 0));
      await tester.pump();

      expect(tester.getTopLeft(_face), parked - const Offset(40, 0));
    });

    testWidgets('the keyboard lifts the pill above it', (tester) async {
      await showPill(tester);
      await tester.drag(_face, const Offset(0, 2000));
      await tester.pump();

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();

      expect(tester.getBottomRight(_face).dy, _view.height - 300);
    });

    testWidgets('a drag opens no log', (tester) async {
      await showPill(tester);

      await tester.drag(_face, const Offset(-50, 100));
      await tester.pumpAndSettle();

      expect(find.byType(RequestLogListScreen), findsNothing);
    });
  });

  group('tap', () {
    testWidgets(
      'a tap opens the log through navigatorKey, a second closes it',
      (tester) async {
        await showPill(tester);

        await tester.tap(_face);
        await tester.pumpAndSettle();

        expect(find.byType(RequestLogListScreen), findsOneWidget);
        expect(navigatorKey.currentState!.canPop(), isTrue);

        await tester.tap(_face);
        await tester.pumpAndSettle();

        expect(find.byType(RequestLogListScreen), findsNothing);
      },
    );

    testWidgets('a tap beside the pill reaches the screen below', (
      tester,
    ) async {
      await showPill(tester);

      await tester.tapAt(tester.getBottomLeft(_face) + const Offset(-20, 20));

      expect(screenTaps, 1);
    });

    testWidgets('the pill is an AppTapArea with a semantics label', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await showPill(tester);

      expect(_face, findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Open the request log')),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });

  testWidgets('the badge counts failed calls as they arrive', (tester) async {
    await showPill(tester);

    expect(find.descendant(of: _pill, matching: find.text('1')), findsNothing);

    logger.store.add(_failedEntry(1));
    await tester.pump();

    expect(
      find.descendant(of: _pill, matching: find.text('1')),
      findsOneWidget,
    );
  });
}
