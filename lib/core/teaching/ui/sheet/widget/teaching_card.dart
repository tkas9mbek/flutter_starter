import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

// Labels are dev-only English, like the dev menu.
class TeachingCard extends StatelessWidget {
  const TeachingCard({required this.teaching, super.key});

  final Teaching teaching;

  void copyPath(BuildContext context, String path) {
    unawaited(Clipboard.setData(ClipboardData(text: path)));
    NotificationSnackBar.show(
      context,
      NotificationSnackBar.information(text: 'Copied $path'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GroupedRowsCard(
      children: [
        AppListTile(title: teaching.pattern, subtitle: teaching.summary),
        AppListTile(title: 'Rules', subtitle: teaching.ruleIds.join(' · ')),
        for (final path in teaching.sources) ...[
          AppListTile(
            icon: UiSvgIcons.documentGlyph,
            title: path,
            onTap: () => copyPath(context, path),
          ),
        ],
      ],
    );
  }
}
