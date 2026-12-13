import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/network_image_avatar.dart';
import 'package:starter_uikit/widgets/status/custom_circular_progress_indicator.dart';

import '../../support/pump_app.dart';

void main() => group('NetworkImageAvatar', () {
  testWidgets('shows an onPrimary spinner on a theme avatar fill', (
    tester,
  ) async {
    await tester.pumpApp(
      const NetworkImageAvatar(imageUrl: 'bad-url', name: 'alex', size: 48),
      settle: false,
    );

    final avatar = find.byType(NetworkImageAvatar);
    final theme = ThemeProvider.of(tester.element(avatar)).theme;
    final circle = tester.widget<Container>(
      find.descendant(of: avatar, matching: find.byType(Container)).first,
    );
    final spinner = tester.widget<CustomCircularProgressIndicator>(
      find.byType(CustomCircularProgressIndicator),
    );

    expect(
      theme.avatarFills,
      contains((circle.decoration! as BoxDecoration).color),
    );
    expect(spinner.color, theme.onPrimary);
  });
});
