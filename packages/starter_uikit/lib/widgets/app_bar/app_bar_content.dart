import 'package:flutter/material.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';

// Width of the back chevron's tap area (12 + 24 + 16).
const _sideInset = 52.0;
// Title and subtitle lines must still fit the default 52 px bar.
const _withSubtitleMaxScale = 1.15;

/// Lays out the inner content shared by most app bars: a centered [title]
/// with optional [subtitle], trailing [actions], and a back chevron implied
/// automatically when the route can pop.
class AppBarContent extends StatelessWidget {
  const AppBarContent({
    required this.title,
    this.automaticallyImplyLeading = true,
    this.subtitle,
    this.actions,
    super.key,
  });

  final String title;
  final Widget? subtitle;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Clear of the chevron on both sides, so the title stays centred.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _sideInset),
          child: _TitleBlock(title: title, subtitle: subtitle),
        ),
        // Asks this route, not the navigator: a covered screen would otherwise keep a chevron after the pop.
        if (automaticallyImplyLeading &&
            (ModalRoute.canPopOf(context) ?? false)) ...[
          Align(
            alignment: Alignment.topLeft,
            child: AppTapArea(
              onTap: () => Navigator.pop(context),
              semanticLabel: UikitLocalizer.of(context).back,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 17, 16, 12),
                child: SvgIcon(
                  UiSvgIcons.chevronLeft,
                  color: theme.textPrimary,
                ),
              ),
            ),
          ),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [...?actions],
          ),
        ),
      ],
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.title, this.subtitle});

  final String title;
  final Widget? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    if (subtitle == null) {
      return MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Column(children: [const SizedBox(height: 12), _Title(title)]),
      );
    }

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _withSubtitleMaxScale,
      child: Column(
        children: [
          const Spacer(flex: 1),
          _Title(title),
          const SizedBox(height: 2),
          DefaultTextStyle.merge(
            style: textStyles.regularBody12.copyWith(
              color: theme.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: subtitle!,
          ),
          const Spacer(flex: 3),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final textStyles = ThemeProvider.of(context).textStyles;

    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: textStyles.mediumTitle20,
    );
  }
}
