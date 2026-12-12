import 'dart:async';

import 'package:flutter/material.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_sheet.dart';
import 'package:starter/features/application/environment/ui/switcher/widget/tap_activator.dart';

/// Reveals the hidden [DevMenuSheet] when [child] is tapped repeatedly — the
/// only way to reach the environment switcher and the other dev tools, since
/// none of them has a permanently visible entry point.
class DevModeActivator extends StatelessWidget {
  const DevModeActivator({required this.child, super.key});

  final Widget child;

  void openDevMenu(BuildContext context) =>
      unawaited(DevMenuSheet.show(context));

  @override
  Widget build(BuildContext context) {
    return TapActivator(onActivated: () => openDevMenu(context), child: child);
  }
}
