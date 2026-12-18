import 'package:flutter/material.dart';
import 'package:starter/features/note/ui/editor/bloc/link_preview_bloc.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/bordered_card.dart';
import 'package:starter_uikit/widgets/status/custom_circular_progress_indicator.dart';
import 'package:starter_uikit/widgets/status/failure_widget.dart';

// The only switch on LinkPreviewState. Idle takes no space, so the gap above the card shows only with content.
class LinkPreviewCard extends StatelessWidget {
  const LinkPreviewCard({required this.state, this.onRetry, super.key});

  final LinkPreviewState state;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    final Widget? content = switch (state) {
      IdleLinkPreviewState() => null,
      LoadingLinkPreviewState() => BorderedCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CustomCircularProgressIndicator.adaptive(size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                Localizer.of(context).noteLinkPreviewLoading,
                style: textStyles.regularBody14.copyWith(
                  color: theme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
      SuccessLinkPreviewState(:final preview) => BorderedCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(preview.title, style: textStyles.mediumBody14),
            if (preview.description case final description?) ...[
              const SizedBox(height: 4),
              Text(
                description,
                style: textStyles.regularBody12.copyWith(
                  color: theme.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              preview.host,
              style: textStyles.regularBody12.copyWith(color: theme.accent),
            ),
          ],
        ),
      ),
      FailureLinkPreviewState(:final exception) => FailureWidget.small(
        exception: exception,
        onRetry: onRetry,
      ),
    };

    if (content == null) {
      return const SizedBox.shrink();
    }

    return Padding(padding: const EdgeInsets.only(top: 12), child: content);
  }
}
