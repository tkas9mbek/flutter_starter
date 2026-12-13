import 'dart:async';

import 'package:flutter/material.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_sheet.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

class PatternTile extends StatelessWidget {
  const PatternTile({required this.teaching, super.key});

  final Teaching teaching;

  void openSheet(BuildContext context) => unawaited(
    TeachingSheet.show(context, teachings: [teaching], showAllPatterns: false),
  );

  @override
  Widget build(BuildContext context) {
    return AppListTile(
      title: teaching.pattern,
      subtitle: teaching.ruleIds.join(' · '),
      onTap: () => openSheet(context),
    );
  }
}
