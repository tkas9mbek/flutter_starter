import 'package:flutter_test/flutter_test.dart';
import 'package:starter_uikit/widgets/misc/grouped_row.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';
import 'package:starter_uikit/widgets/misc/thin_horizontal_divider.dart';

import '../../support/pump_app.dart';

void main() => group('GroupedRowsCard', () {
  testWidgets('separates rows with dividers only between them', (tester) async {
    await tester.pumpApp(
      const GroupedRowsCard(
        children: [
          GroupedRow(title: 'First'),
          GroupedRow(title: 'Second'),
          GroupedRow(title: 'Third'),
        ],
      ),
    );

    expect(find.text('First'), findsOneWidget);
    expect(find.text('Third'), findsOneWidget);
    expect(find.byType(ThinHorizontalDivider), findsNWidgets(2));
  });

  testWidgets('routes taps to the tapped row', (tester) async {
    final tapped = <String>[];

    await tester.pumpApp(
      GroupedRowsCard(
        children: [
          GroupedRow(title: 'First', onTap: () => tapped.add('First')),
          GroupedRow(title: 'Second', onTap: () => tapped.add('Second')),
        ],
      ),
    );
    await tester.tap(find.text('Second'));

    expect(tapped, ['Second']);
  });
});
