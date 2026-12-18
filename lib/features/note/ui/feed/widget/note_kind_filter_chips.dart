import 'package:flutter/material.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/common/model/note_kind_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';
import 'package:starter_uikit/widgets/misc/bordered_card.dart';

// "All" first, then one chip per kind; [selected] null means no filter.
class NoteKindFilterChips extends StatelessWidget {
  const NoteKindFilterChips({
    required this.onSelected,
    this.selected,
    super.key,
  });

  final NoteKind? selected;
  final ValueChanged<NoteKind?> onSelected;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _KindChip.all(
            label: localizer.noteFilterAll,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final kind in NoteKind.values) ...[
            const SizedBox(width: 8),
            _KindChip.of(
              NoteKindUiModel.from(kind, localizer),
              selected: kind == selected,
              onTap: () => onSelected(kind),
            ),
          ],
        ],
      ),
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip.all({
    required this.label,
    required this.selected,
    required this.onTap,
  }) : icon = null;

  _KindChip.of(
    NoteKindUiModel kindUi, {
    required this.selected,
    required this.onTap,
  }) : label = kindUi.label,
       icon = kindUi.icon;

  final String label;
  final String? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;
    final color = selected ? theme.accent : theme.textSecondary;

    return BorderedCard(
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            SvgIcon(icon!, size: 16, color: color),
            const SizedBox(width: 6),
          ],
          Text(label, style: textStyles.mediumBody14.copyWith(color: color)),
        ],
      ),
    );
  }
}
