import 'package:flutter/material.dart';
import 'package:starter_uikit/widgets/misc/bordered_card.dart';
import 'package:starter_uikit/widgets/misc/thin_horizontal_divider.dart';

/// An [BorderedCard] stacking rows with thin dividers between them.
class GroupedRowsCard extends StatelessWidget {
  const GroupedRowsCard({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return BorderedCard(
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i != 0) ...[const ThinHorizontalDivider()],
            children[i],
          ],
        ],
      ),
    );
  }
}
