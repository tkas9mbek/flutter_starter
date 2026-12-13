import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_toolkit/l10n/generated/l10n.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

// ThemeProvider above MaterialApp (as in the app, so overlays read the theme), and a Scaffold as Material ancestor.
Widget wrapApp(Widget child) => ThemeProvider(
  child: MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: const [
      UikitLocalizer.delegate,
      ToolkitLocalizer.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: UikitLocalizer.delegate.supportedLocales,
    home: Scaffold(body: child),
  ),
);

extension PumpAppX on WidgetTester {
  // Pass `settle: false` for endless animations (spinners), where `pumpAndSettle` would never return.
  Future<void> pumpApp(Widget child, {bool settle = true}) async {
    await pumpWidget(wrapApp(child));

    if (settle) {
      await pumpAndSettle();
    } else {
      await pump(const Duration(milliseconds: 100));
    }
  }

  // AnimatedVisibility keeps hidden content at opacity 0, so "is the error shown" means opacity 1, not findsOneWidget.
  double fadeOpacityOf(Finder finder) => widget<AnimatedOpacity>(
    find.ancestor(of: finder, matching: find.byType(AnimatedOpacity)).first,
  ).opacity;

  UikitLocalizer get uikitL10n =>
      UikitLocalizer.of(element(find.byType(Scaffold)));

  ToolkitLocalizer get toolkitL10n =>
      ToolkitLocalizer.of(element(find.byType(Scaffold)));
}
