import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/l10n/generated/l10n.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

// ThemeProvider above MaterialApp, as in the app, so pushed sheets find it; pumpAndSettle after to load localization.
Widget wrapApp(Widget child, {String language = 'ru', double textScale = 1}) =>
    ThemeProvider(
      child: MaterialApp(
        locale: Locale(language),
        localizationsDelegates: const [
          Localizer.delegate,
          UikitLocalizer.delegate,
          ToolkitLocalizer.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: Localizer.delegate.supportedLocales,
        builder: textScale == 1
            ? null
            : (context, app) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                child: app!,
              ),
        home: child,
      ),
    );

// Adds a Scaffold ancestor, for leaf widgets (cards, tiles) that aren't full screens.
Widget wrapWidget(
  Widget child, {
  String language = 'ru',
  double textScale = 1,
}) => wrapApp(
  Scaffold(body: child),
  language: language,
  textScale: textScale,
);

extension PumpScreenX on WidgetTester {
  // A tall viewport puts the whole screen in view, tappable without scrolling; it resets when the test ends.
  Future<void> pumpTall(Widget child) async {
    view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);

    await pumpWidget(child);
    await pumpAndSettle();
  }

  // Every Text in the first scroll view, in order; compare two lists to prove two screens render the same.
  List<String> visibleTexts() => widgetList<Text>(
    find.descendant(
      of: find.byType(SingleChildScrollView).first,
      matching: find.byType(Text),
    ),
  ).map((text) => text.data ?? '').toList();
}
