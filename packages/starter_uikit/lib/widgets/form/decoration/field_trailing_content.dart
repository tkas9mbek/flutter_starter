import 'package:flutter/material.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';
import 'package:starter_uikit/widgets/status/custom_circular_progress_indicator.dart';

/// Trailing slots of the uikit text fields: one of loading indicator, custom
/// [suffix], clear button or obscure toggle, then the [maxLength] counter.
class FieldTrailingContent extends StatelessWidget {
  const FieldTrailingContent({
    required this.loading,
    required this.suffix,
    required this.hasClearButton,
    required this.canObscureText,
    required this.obscureText,
    required this.maxLength,
    required this.value,
    required this.onCleared,
    required this.onObscureToggled,
    super.key,
  });

  final bool loading;
  final Widget? suffix;
  final bool hasClearButton;
  final bool canObscureText;
  final bool obscureText;
  final int? maxLength;
  final String value;
  final VoidCallback onCleared;
  final VoidCallback onObscureToggled;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    return Row(
      children: [
        if (loading) ...[
          const SizedBox(width: 12),
          const CustomCircularProgressIndicator.adaptive(size: 20),
        ] else if (suffix != null) ...[
          const SizedBox(width: 12),
          suffix!,
        ] else if (hasClearButton) ...[
          const SizedBox(width: 12),
          AppTapArea(
            onTap: onCleared,
            semanticLabel: UikitLocalizer.of(context).clearField,
            child: SvgIcon(
              UiSvgIcons.closeMark,
              size: 20,
              color: theme.textTertiary,
            ),
          ),
        ] else if (canObscureText) ...[
          const SizedBox(width: 12),
          AppTapArea(
            onTap: onObscureToggled,
            semanticLabel: UikitLocalizer.of(context).togglePasswordVisibility,
            child: SvgIcon(
              obscureText ? UiSvgIcons.eyeSlash : UiSvgIcons.eyeOpen,
              size: 20,
              color: theme.textTertiary,
            ),
          ),
        ],
        if (maxLength != null) ...[
          const SizedBox(width: 12),
          Text(
            value.isEmpty ? maxLength.toString() : '${value.length}/$maxLength',
            style: textStyles.regularBody12.copyWith(color: theme.textTertiary),
          ),
        ],
      ],
    );
  }
}
