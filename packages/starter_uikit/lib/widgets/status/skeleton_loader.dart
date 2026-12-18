import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:starter_uikit/theme/app_radii.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

/// How an [SkeletonLoader] group renders.
enum SkeletonMode {
  /// Animated shimmer sweep (default), paused in background and when the
  /// platform disables animations.
  animated,

  /// Shapes are drawn in the base color with no animation.
  static,

  /// No skeleton styling — the child is shown as-is.
  disabled,
}

/// One shimmer animation for a whole loading area: fill it with static
/// [SkeletonBox]/[SkeletonCircle]/[SkeletonText] shapes. Anything else
/// painted inside is masked into the skeleton, so keep real surfaces outside.
class SkeletonLoader extends StatefulWidget {
  const SkeletonLoader({
    required this.child,
    this.mode = SkeletonMode.animated,
    super.key,
  });

  final Widget child;
  final SkeletonMode mode;

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with WidgetsBindingObserver {
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (foreground != _foreground) {
      setState(() => _foreground = foreground);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mode == SkeletonMode.disabled) {
      return widget.child;
    }

    final theme = ThemeProvider.of(context).theme;
    final animate =
        widget.mode == SkeletonMode.animated &&
        _foreground &&
        !MediaQuery.disableAnimationsOf(context);

    return Shimmer.fromColors(
      enabled: animate,
      period: const Duration(milliseconds: 1500),
      baseColor: theme.shimmerBase,
      highlightColor: theme.shimmerHighlight,
      child: widget.child,
    );
  }
}

/// Static rounded placeholder shape for use inside an [SkeletonLoader]. Has no
/// animation of its own — the surrounding [SkeletonLoader] drives the shimmer.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    this.radius = AppRadii.md,
    this.width,
    this.height,
    super.key,
  });

  final double radius;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: theme.shimmerBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Static circular placeholder (avatar/icon) for use inside an [SkeletonLoader].
class SkeletonCircle extends StatelessWidget {
  const SkeletonCircle({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: theme.shimmerBase,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Static single-line text placeholder for use inside an [SkeletonLoader].
/// Pass [style] to derive the placeholder height from the real text style it
/// stands in for, so the skeleton matches the loaded layout.
class SkeletonText extends StatelessWidget {
  const SkeletonText({
    this.height = 12,
    this.radius = AppRadii.xs,
    this.sampleText = 'Lorem ipsum dolor',
    this.width,
    this.style,
    super.key,
  });

  final double height;
  final double radius;
  final double? width;
  final TextStyle? style;
  final String sampleText;

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(
      width: width,
      height: resolveHeight(context),
      radius: radius,
    );
  }

  /// Height of [sampleText] in [style] at the current text scale, or [height]
  /// when no [style] is given.
  double resolveHeight(BuildContext context) {
    final style = this.style;
    if (style == null) {
      return height;
    }

    final maxWidth = width ?? MediaQuery.sizeOf(context).width;
    final textPainter = TextPainter(
      text: TextSpan(text: sampleText, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: maxWidth);
    final lineHeight = textPainter.height;
    textPainter.dispose();

    return lineHeight;
  }
}
