import 'package:flutter/widgets.dart';

/// [AnimatedSwitcher] with a stacked layout for BLoC state views. Children are
/// keyed by runtime type, so pass a [Key] only to tell apart two states that
/// render the same widget type.
class StackAnimatedSwitcher extends StatelessWidget {
  const StackAnimatedSwitcher({
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.alignment = Alignment.topCenter,
    super.key,
  });

  final Widget child;
  final Duration duration;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: alignment,
        children: [
          ...previousChildren,
          if (currentChild != null) ...[currentChild],
        ],
      ),
      child: KeyedSubtree(
        key: child.key ?? ValueKey(child.runtimeType),
        child: child,
      ),
    );
  }
}
