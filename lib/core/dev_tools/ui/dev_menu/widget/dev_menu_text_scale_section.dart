import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/bloc/dev_text_scale_cubit.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/widget/dev_menu_section.dart';
import 'package:starter_uikit/theme/app_colors.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

// Scales the app's text on top of the system size, to check layouts at accessibility sizes.
class DevMenuTextScaleSection extends StatefulWidget {
  const DevMenuTextScaleSection({super.key});

  @override
  State<DevMenuTextScaleSection> createState() =>
      _DevMenuTextScaleSectionState();
}

class _DevMenuTextScaleSectionState extends State<DevMenuTextScaleSection> {
  static const _factors = [0.85, 1.0, 1.15, 1.3, 1.5, 2.0];

  // Applied on release: the sheet's own text rescales and would move the track mid-drag.
  int? _draggedStop;

  String formatPercent(double factor) => '${(factor * 100).round()}%';

  int findClosestStop(double factor) {
    var closest = 0;

    for (var stop = 1; stop < _factors.length; stop++) {
      if ((_factors[stop] - factor).abs() <
          (_factors[closest] - factor).abs()) {
        closest = stop;
      }
    }

    return closest;
  }

  void onDragged(double stop) => setState(() => _draggedStop = stop.round());

  void onReleased(double stop) {
    setState(() => _draggedStop = null);
    context.read<DevTextScaleCubit>().selectFactor(_factors[stop.round()]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return BlocBuilder<DevTextScaleCubit, double>(
      builder: (context, factor) {
        final shownStop = _draggedStop ?? findClosestStop(factor);

        return DevMenuSection(
          title: 'Text scale',
          children: [
            Column(
              children: [
                AppListTile(
                  title: 'Factor',
                  value: formatPercent(_factors[shownStop]),
                ),
                Slider(
                  value: shownStop.toDouble(),
                  max: (_factors.length - 1).toDouble(),
                  divisions: _factors.length - 1,
                  activeColor: theme.accent,
                  inactiveColor: theme.border,
                  overlayColor: const WidgetStatePropertyAll(
                    AppColors.transparent,
                  ),
                  semanticFormatterCallback: (stop) =>
                      formatPercent(_factors[stop.round()]),
                  onChanged: onDragged,
                  onChangeEnd: onReleased,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
