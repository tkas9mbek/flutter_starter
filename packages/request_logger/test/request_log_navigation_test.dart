import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/data/request_log_response.dart';
import 'package:request_logger/overlay/request_logger_draggable_pill.dart';
import 'package:request_logger/screen/request_log_details_screen.dart';
import 'package:request_logger/screen/request_log_list_screen.dart';
import 'package:request_logger/store/in_memory_request_log_store.dart';
import 'package:request_logger/strings/request_logger_strings.dart';
import 'package:request_logger/widget/request_logger_button.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';

const _home = Key('home');
const _envLabel = 'mock';

final _fixedPill = find.text(_envLabel);
final _draggablePill = find.descendant(
  of: find.byType(RequestLoggerDraggablePill),
  matching: find.byType(AppTapArea),
);

RequestLogEntry _entry() => RequestLogEntry(
  id: 1,
  startedAt: DateTime(2026),
  request: RequestLogRequest(
    method: 'GET',
    uri: Uri.parse('https://api.test/tasks'),
  ),
  response: RequestLogResponse(receivedAt: DateTime(2026), statusCode: 200),
  duration: const Duration(milliseconds: 5),
);

void main() {
  late RequestLogger logger;
  late GlobalKey<NavigatorState> navigatorKey;

  setUp(() {
    logger = RequestLogger(store: InMemoryRequestLogStore());
    navigatorKey = GlobalKey<NavigatorState>();
  });

  tearDown(() => logger.overlay.dismiss());

  // The fixed pill sits above the navigator, as the app's environment banner does.
  Widget app() => ThemeProvider(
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
      builder: (context, child) => Stack(
        children: [
          child!,
          Align(
            alignment: Alignment.bottomCenter,
            child: RequestLoggerButton(
              label: _envLabel,
              navigatorKey: navigatorKey,
              logger: logger,
            ),
          ),
        ],
      ),
      home: const Scaffold(key: _home),
    ),
  );

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
  }

  Future<void> showDraggablePill(WidgetTester tester) async {
    logger.overlay.show(
      tester.element(find.byKey(_home)),
      navigatorKey: navigatorKey,
    );
    await tester.pump();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('the fixed pill', () {
    testWidgets('a tap opens the log, a second tap closes it', (tester) async {
      await pumpApp(tester);

      await tapAndSettle(tester, _fixedPill);

      expect(find.byType(RequestLogListScreen), findsOneWidget);
      expect(logger.navigation.isOpen.value, isTrue);

      await tapAndSettle(tester, _fixedPill);

      expect(find.byType(RequestLogListScreen), findsNothing);
      expect(logger.navigation.isOpen.value, isFalse);
      expect(navigatorKey.currentState!.canPop(), isFalse);
    });

    testWidgets('a tap from the details closes them with the list', (
      tester,
    ) async {
      logger.store.add(_entry());
      await pumpApp(tester);
      await tapAndSettle(tester, _fixedPill);

      await tapAndSettle(tester, find.text('/tasks'));

      expect(find.byType(RequestLogDetailsScreen), findsOneWidget);

      await tapAndSettle(tester, _fixedPill);

      expect(find.byType(RequestLogDetailsScreen), findsNothing);
      expect(find.byType(RequestLogListScreen), findsNothing);
      expect(navigatorKey.currentState!.canPop(), isFalse);
    });

    testWidgets('its screen-reader label says what a tap does', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      expect(
        find.bySemanticsLabel(RegExp('Open the request log')),
        findsOneWidget,
      );

      await tapAndSettle(tester, _fixedPill);

      expect(
        find.bySemanticsLabel(RegExp('Close the request log')),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });

  group('both pills share the open log', () {
    testWidgets('the draggable pill closes the log the fixed one opened', (
      tester,
    ) async {
      await pumpApp(tester);
      await showDraggablePill(tester);
      await tapAndSettle(tester, _fixedPill);

      await tapAndSettle(tester, _draggablePill);

      expect(find.byType(RequestLogListScreen), findsNothing);
      expect(navigatorKey.currentState!.canPop(), isFalse);
    });

    testWidgets('the fixed pill closes the log the draggable one opened', (
      tester,
    ) async {
      await pumpApp(tester);
      await showDraggablePill(tester);
      await tapAndSettle(tester, _draggablePill);

      expect(find.byType(RequestLogListScreen), findsOneWidget);

      await tapAndSettle(tester, _fixedPill);

      expect(find.byType(RequestLogListScreen), findsNothing);
      expect(navigatorKey.currentState!.canPop(), isFalse);
    });
  });

  testWidgets('a log whose navigator is gone counts as closed', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, _fixedPill);

    await tester.pumpWidget(const SizedBox.shrink());

    expect(logger.navigation.isOpen.value, isFalse);

    await pumpApp(tester);
    await tapAndSettle(tester, _fixedPill);

    expect(find.byType(RequestLogListScreen), findsOneWidget);
  });

  testWidgets('opening an open log brings it back on top', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, _fixedPill);
    final logRoute = ModalRoute.of(
      tester.element(find.byType(RequestLogListScreen)),
    );
    unawaited(
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Text('dev screen')),
      ),
    );
    await tester.pumpAndSettle();

    await logger.navigation.open(navigatorKey.currentState!);
    await tester.pumpAndSettle();

    expect(find.text('dev screen'), findsNothing);
    expect(logRoute!.isCurrent, isTrue);
  });

  group('the settings action', () {
    testWidgets('is hidden when the host passes no onSettings', (tester) async {
      await pumpApp(tester);
      await tapAndSettle(tester, _fixedPill);

      expect(find.byTooltip('Settings'), findsNothing);
    });

    testWidgets('opens the host sheet; a pill tap then closes it all', (
      tester,
    ) async {
      logger = RequestLogger(
        store: InMemoryRequestLogStore(),
        onSettings: (context) => showModalBottomSheet<void>(
          context: context,
          builder: (_) => const Text('dev menu'),
        ),
      );
      await pumpApp(tester);
      await tapAndSettle(tester, _fixedPill);

      await tapAndSettle(tester, find.byTooltip('Settings'));

      expect(find.text('dev menu'), findsOneWidget);

      await tapAndSettle(tester, _fixedPill);

      expect(find.text('dev menu'), findsNothing);
      expect(find.byType(RequestLogListScreen), findsNothing);
      expect(navigatorKey.currentState!.canPop(), isFalse);
    });

    testWidgets('takes its tooltip from the strings', (tester) async {
      logger = RequestLogger(
        store: InMemoryRequestLogStore(),
        strings: const RequestLoggerStrings(settings: 'Dev menu'),
        onSettings: (_) {},
      );
      await pumpApp(tester);
      await tapAndSettle(tester, _fixedPill);

      expect(find.byTooltip('Dev menu'), findsOneWidget);
    });
  });
}
