import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_uikit/configs/ui_consts.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/app_theme.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';

import '../../support/pump_app.dart';

void main() {
  SvgPicture pictureOf(WidgetTester tester) =>
      tester.widget<SvgPicture>(find.byType(SvgPicture));

  group('SvgIcon', () {
    testWidgets('loads the uikit asset at the given size', (tester) async {
      await tester.pumpApp(const SvgIcon(UiSvgIcons.chevronLeft, size: 20));

      final picture = pictureOf(tester);
      final loader = picture.bytesLoader as SvgAssetLoader;

      expect(loader.assetName, UiSvgIcons.chevronLeft);
      expect(loader.packageName, UiConsts.package);
      expect((picture.width, picture.height), (20, 20));
    });

    testWidgets('tints with color, or keeps the SVG colors without one', (
      tester,
    ) async {
      final accent = AppTheme.light().accent;

      await tester.pumpApp(SvgIcon(UiSvgIcons.chevronLeft, color: accent));

      expect(
        pictureOf(tester).colorFilter,
        ColorFilter.mode(accent, BlendMode.srcIn),
      );

      await tester.pumpApp(const SvgIcon(UiSvgIcons.chevronLeft));

      expect(pictureOf(tester).colorFilter, isNull);
    });
  });
}
