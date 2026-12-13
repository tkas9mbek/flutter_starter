import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/copy/request_log_clipboard.dart';
import 'package:request_logger/copy/request_log_curl_builder.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/data/request_log_response.dart';
import 'package:request_logger/screen/request_log_details_screen.dart';
import 'package:request_logger/screen/request_log_list_screen.dart';
import 'package:request_logger/store/in_memory_request_log_store.dart';
import 'package:request_logger/strings/request_logger_strings.dart';
import 'package:request_logger/widget/request_logger_button.dart';
import 'package:starter_test_support/fake_http_client_adapter.dart';
import 'package:starter_toolkit/data/interceptor/app_error_interceptor.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/app_theme.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';
import 'package:starter_uikit/widgets/misc/status_pill.dart';

Widget _app(Widget home, {GlobalKey<NavigatorState>? navigatorKey}) =>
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
        home: home,
      ),
    );

Future<void> _logCall(String path, {int status = 200}) async {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = FakeHttpClientAdapter(
      (_) async => jsonBody({'ok': status < 400}, statusCode: status),
    )
    ..interceptors.add(RequestLogger.dioInterceptor());

  try {
    await dio.get<dynamic>(path);
  } on DioException {
    // The failing call is still captured by the interceptor.
  }
}

Future<void> _logConnectionFailure(String path) async {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = FakeHttpClientAdapter(
      (options) async => throw DioException.connectionError(
        requestOptions: options,
        reason: 'Failed host lookup',
      ),
    )
    ..interceptors.addAll([
      const AppErrorInterceptor(),
      RequestLogger.dioInterceptor(),
    ]);

  try {
    await dio.get<dynamic>(path);
  } on DioException {
    // Captured by the interceptor.
  }
}

final class _FakeClipboard implements RequestLogClipboard {
  final copied = <String>[];

  @override
  Future<void> copy(String text) async => copied.add(text);
}

RequestLogEntry _entry(int id, String path, {int? code}) => RequestLogEntry(
  id: id,
  startedAt: DateTime(2026),
  request: RequestLogRequest(
    method: 'POST',
    uri: Uri.parse('https://api.test$path'),
    headers: const {'accept': 'application/json'},
    body: const {'title': 'Buy milk'},
  ),
  response: code == null
      ? null
      : RequestLogResponse(receivedAt: DateTime(2026), statusCode: code),
  duration: code == null ? null : const Duration(milliseconds: 5),
);

RequestLogger _loggerWith(
  List<RequestLogEntry> entries, {
  RequestLoggerStrings strings = const RequestLoggerStrings(),
  RequestLogClipboard? clipboard,
}) {
  final store = InMemoryRequestLogStore();
  entries.reversed.forEach(store.add);

  return RequestLogger(
    store: store,
    strings: strings,
    clipboard: clipboard ?? _FakeClipboard(),
  );
}

void main() {
  final store = RequestLogger.instance.store;

  setUp(store.clear);

  testWidgets('shows the empty state when nothing was logged', (tester) async {
    await tester.pumpWidget(_app(const RequestLogListScreen()));
    await tester.pumpAndSettle();

    expect(find.text('No requests logged yet'), findsOneWidget);
  });

  testWidgets('lists captured calls newest first and live-updates', (
    tester,
  ) async {
    await tester.runAsync(() => _logCall('/profile'));
    await tester.pumpWidget(_app(const RequestLogListScreen()));
    await tester.pumpAndSettle();

    expect(find.text('/profile'), findsOneWidget);
    expect(find.text('GET'), findsOneWidget);

    await tester.runAsync(() => _logCall('/tasks', status: 500));
    await tester.pumpAndSettle();

    expect(find.text('/tasks'), findsOneWidget);
    final newest = tester.getTopLeft(find.text('/tasks')).dy;
    final oldest = tester.getTopLeft(find.text('/profile')).dy;
    expect(newest, lessThan(oldest));
  });

  testWidgets('reads a given store instead of the shared one', (tester) async {
    final logger = RequestLogger();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = FakeHttpClientAdapter((_) async => jsonBody({}))
      ..interceptors.add(logger.interceptor);
    await tester.runAsync(() => dio.get<dynamic>('/own'));
    await tester.runAsync(() => _logCall('/shared'));

    await tester.pumpWidget(_app(RequestLogListScreen(store: logger.store)));
    await tester.pumpAndSettle();

    expect(find.text('/own'), findsOneWidget);
    expect(find.text('/shared'), findsNothing);
  });

  testWidgets('status pills are coloured by HTTP status class', (tester) async {
    await tester.runAsync(() async {
      await _logCall('/ok');
      await _logCall('/missing', status: 404);
      await _logCall('/boom', status: 500);
    });
    await tester.pumpWidget(_app(const RequestLogListScreen()));
    await tester.pumpAndSettle();

    final theme = AppTheme.light();
    Color pillColor(String label) =>
        tester.widget<StatusPill>(find.widgetWithText(StatusPill, label)).color;

    expect(pillColor('200'), theme.success);
    expect(pillColor('404'), theme.warning);
    expect(pillColor('500'), theme.error);
  });

  testWidgets('the trash action clears the list', (tester) async {
    await tester.runAsync(() => _logCall('/profile'));
    await tester.pumpWidget(_app(const RequestLogListScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();

    expect(find.text('No requests logged yet'), findsOneWidget);
    expect(store.entries.value, isEmpty);
  });

  testWidgets('the environment pill opens the log list', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _app(
        Stack(
          children: [
            const SizedBox.expand(),
            Align(
              alignment: Alignment.topRight,
              child: RequestLoggerButton(
                label: 'mock',
                navigatorKey: navigatorKey,
              ),
            ),
          ],
        ),
        navigatorKey: navigatorKey,
      ),
    );

    await tester.tap(find.text('mock'));
    await tester.pumpAndSettle();

    expect(find.byType(RequestLogListScreen), findsOneWidget);
  });

  testWidgets('a failed call shows its error type and message', (tester) async {
    await tester.runAsync(() => _logConnectionFailure('/tasks'));
    await tester.pumpWidget(_app(const RequestLogListScreen()));
    await tester.pumpAndSettle();

    expect(find.text('connectionError'), findsOneWidget);

    await tester.tap(find.text('/tasks'));
    await tester.pumpAndSettle();
    expect(find.byType(RequestLogDetailsScreen), findsOneWidget);
    expect(
      find.textContaining('connectionError', findRichText: true),
      findsWidgets,
    );

    await tester.tap(find.text('Error'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Failed host lookup'), findsWidgets);
    expect(find.textContaining('Instance of'), findsNothing);
  });

  testWidgets('search by path narrows the list and explains no match', (
    tester,
  ) async {
    final logger = _loggerWith([
      _entry(1, '/profile', code: 200),
      _entry(2, '/tasks', code: 200),
    ]);
    await tester.pumpWidget(_app(RequestLogListScreen(logger: logger)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'prof');
    await tester.pumpAndSettle();

    expect(find.text('/profile'), findsOneWidget);
    expect(find.text('/tasks'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nothing-like-it');
    await tester.pumpAndSettle();

    expect(find.text('/profile'), findsNothing);
    expect(find.text('Nothing matches the search'), findsOneWidget);
  });

  testWidgets('status chips filter all, success, failed and pending', (
    tester,
  ) async {
    final logger = _loggerWith([
      _entry(1, '/ok', code: 200),
      _entry(2, '/boom', code: 500),
      _entry(3, '/waiting'),
    ]);
    await tester.pumpWidget(_app(RequestLogListScreen(logger: logger)));
    await tester.pump();

    Future<List<String>> visibleAfter(String chip) async {
      await tester.tap(find.text(chip));
      await tester.pump();

      return [
        '/ok',
        '/boom',
        '/waiting',
      ].where((path) => find.text(path).evaluate().isNotEmpty).toList();
    }

    expect(await visibleAfter('Success'), ['/ok']);
    expect(await visibleAfter('Failed'), ['/boom']);
    expect(await visibleAfter('Pending'), ['/waiting']);
    expect(await visibleAfter('All'), ['/ok', '/boom', '/waiting']);
  });

  testWidgets('details of a pending call update when its response lands', (
    tester,
  ) async {
    final pending = _entry(1, '/tasks');
    final logger = _loggerWith([pending]);
    await tester.pumpWidget(
      _app(RequestLogDetailsScreen(entry: pending, logger: logger)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Status: —', findRichText: true), findsOneWidget);

    logger.store.update(
      pending.complete(
        duration: const Duration(milliseconds: 5),
        response: RequestLogResponse(
          receivedAt: DateTime(2026),
          statusCode: 201,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Status: 201', findRichText: true), findsOneWidget);
  });

  testWidgets('the cURL action copies the built command', (tester) async {
    final clipboard = _FakeClipboard();
    final entry = _entry(1, '/tasks', code: 201);
    final logger = _loggerWith([entry], clipboard: clipboard);
    await tester.pumpWidget(
      _app(RequestLogDetailsScreen(entry: entry, logger: logger)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Copy cURL'));
    await tester.pump();

    expect(clipboard.copied, [
      const RequestLogCurlBuilder().build(entry.request),
    ]);
    expect(find.text('Copied to clipboard'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('overridden strings replace the screen title', (tester) async {
    final logger = _loggerWith(
      [],
      strings: const RequestLoggerStrings(title: 'Network', emptyList: 'Idle'),
    );
    await tester.pumpWidget(_app(RequestLogListScreen(logger: logger)));
    await tester.pumpAndSettle();

    expect(find.text('Network'), findsOneWidget);
    expect(find.text('Idle'), findsOneWidget);
    expect(find.text('Requests'), findsNothing);
  });

  testWidgets('the environment pill is an AppTapArea with a semantics label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _app(
        Center(
          child: RequestLoggerButton(label: 'mock', navigatorKey: navigatorKey),
        ),
        navigatorKey: navigatorKey,
      ),
    );

    expect(
      find.descendant(
        of: find.byType(RequestLoggerButton),
        matching: find.byType(AppTapArea),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp('Open the request log')),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
