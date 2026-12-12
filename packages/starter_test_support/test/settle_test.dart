import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_test_support/settle.dart';

class _DelayedLabel extends StatefulWidget {
  const _DelayedLabel();

  @override
  State<_DelayedLabel> createState() => _DelayedLabelState();
}

class _DelayedLabelState extends State<_DelayedLabel> {
  var _label = 'waiting';

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(
      const Duration(milliseconds: 500),
      () => setState(() => _label = 'done'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Text(_label);
  }
}

void main() {
  testWidgets('returns under an endless progress indicator', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: CircularProgressIndicator())),
    );

    await settle(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('advances time far enough for a short delay to land', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(children: [CircularProgressIndicator(), _DelayedLabel()]),
      ),
    );

    await settle(tester);

    expect(find.text('done'), findsOneWidget);
  });
}
