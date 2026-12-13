import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_uikit/theme/app_text_styles.dart';
import 'package:starter_uikit/theme/app_theme.dart';
import 'package:starter_uikit/widgets/text/section_label.dart';

import '../../support/pump_app.dart';

void main() {
  final theme = AppTheme.light();
  final textStyles = AppTextStyles(theme);

  group('SectionLabel', () {
    testWidgets('shows the text in the secondary label style', (tester) async {
      await tester.pumpApp(const SectionLabel('Description'));

      final label = tester.widget<Text>(find.text('Description'));

      expect(
        label.style,
        textStyles.mediumBody13.copyWith(color: theme.textSecondary),
      );
    });

    testWidgets('insets the label like a card row by default', (tester) async {
      await tester.pumpApp(const SectionLabel('Description'));

      final padding = tester.widget<Padding>(
        find
            .ancestor(
              of: find.text('Description'),
              matching: find.byType(Padding),
            )
            .first,
      );

      expect(padding.padding, const EdgeInsets.fromLTRB(16, 0, 16, 8));
    });

    testWidgets('takes a custom padding', (tester) async {
      await tester.pumpApp(
        const SectionLabel('Language', padding: EdgeInsets.zero),
      );

      final padding = tester.widget<Padding>(
        find
            .ancestor(of: find.text('Language'), matching: find.byType(Padding))
            .first,
      );

      expect(padding.padding, EdgeInsets.zero);
    });
  });
}
