import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

/// Circular progress indicator that centres itself (do not wrap it in a
/// [Center]), tinted `theme.accent` unless [color] is set. Prefer the
/// platform-native [CustomCircularProgressIndicator.adaptive].
class CustomCircularProgressIndicator extends StatelessWidget {
  const CustomCircularProgressIndicator({this.size = 24, this.color, super.key})
    : _adaptive = false;

  /// Platform-adaptive variant backed by [CircularProgressIndicator.adaptive].
  const CustomCircularProgressIndicator.adaptive({
    this.size = 24,
    this.color,
    super.key,
  }) : _adaptive = true;

  final Color? color;
  final double size;
  final bool _adaptive;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final indicatorColor = color ?? theme.accent;
    final isCupertino =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;

    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: _adaptive && isCupertino
            ? CupertinoActivityIndicator(
                color: indicatorColor,
                radius: size / 2,
              )
            : CircularProgressIndicator(
                color: indicatorColor,
                strokeWidth: size / 12,
              ),
      ),
    );
  }
}
