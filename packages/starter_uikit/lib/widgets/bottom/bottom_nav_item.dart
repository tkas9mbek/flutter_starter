import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';
import 'package:starter_uikit/widgets/size/safe_vertical_box.dart';

/// A single bottom navigation destination showing an SVG icon above its
/// [title], tinted with the accent color while [isActive] and the tertiary
/// text color otherwise.
class BottomNavItem extends StatelessWidget {
  const BottomNavItem({
    required this.iconPath,
    required this.title,
    required this.isActive,
    required this.onTap,
    this.package,
    super.key,
  });

  final String iconPath;
  final String title;
  final bool isActive;
  final VoidCallback onTap;
  final String? package;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;
    final color = isActive ? theme.accent : theme.textTertiary;

    return Expanded(
      child: AppTapArea(
        onTap: onTap,
        selected: isActive,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            SvgPicture.asset(
              iconPath,
              package: package,
              height: 24,
              width: 24,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const SizedBox(height: 4),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyles.mediumBody12.copyWith(color: color),
              ),
            ),
            const SafeVerticalBox(height: 8, bottom: true),
          ],
        ),
      ),
    );
  }
}
