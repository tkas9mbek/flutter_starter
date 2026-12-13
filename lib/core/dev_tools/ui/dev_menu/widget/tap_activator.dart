import 'dart:async';

import 'package:flutter/material.dart';

// Fires onActivated once child is tapped tapCount times in quick succession.
class TapActivator extends StatefulWidget {
  const TapActivator({
    required this.child,
    required this.onActivated,
    this.tapCount = 7,
    super.key,
  });

  final Widget child;
  final VoidCallback onActivated;
  final int tapCount;

  @override
  State<TapActivator> createState() => _TapActivatorState();
}

class _TapActivatorState extends State<TapActivator> {
  int _tapCount = 0;
  Timer? _timer;

  void onTap() {
    setState(() => _tapCount++);
    if (_tapCount >= widget.tapCount) {
      widget.onActivated();
      setState(() => _tapCount = 0);
    }

    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), () {
      setState(() => _tapCount = 0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // UI-13 exception: a hidden multi-tap trigger, not a control, so it stays out of semantics.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: onTap,
      child: widget.child,
    );
  }
}
