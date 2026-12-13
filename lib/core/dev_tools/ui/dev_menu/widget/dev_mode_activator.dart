import 'dart:async';

import 'package:flutter/material.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/widget/dev_menu_sheet.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/widget/tap_activator.dart';

// Repeated taps open the hidden DevMenuSheet, the only way to reach the environment switcher and other dev tools.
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
