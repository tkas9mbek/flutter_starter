import 'package:flutter_test/flutter_test.dart';

/// Not pumpAndSettle: shimmers and loaders never stop animating, so a fixed number of frames is the only safe wait.
Future<void> settle(WidgetTester tester, {int frames = 2}) async {
  await tester.pump();
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}
