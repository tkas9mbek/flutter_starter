import 'package:flutter/material.dart';
import 'package:starter/core/connectivity/ui/banner/bloc/connectivity_cubit.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

/// Full-width strip saying the device is offline or back online; empty while
/// [state] is hidden. Takes over the status-bar inset when it is the topmost.
class ConnectivityBanner extends StatelessWidget {
  const ConnectivityBanner({required this.state, super.key});

  final ConnectivityState state;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final theme = ThemeProvider.of(context).theme;

    return switch (state) {
      HiddenConnectivityState() => const SizedBox.shrink(),
      OfflineConnectivityState() => _BannerStrip(
        color: theme.error,
        label: localizer.connectivityOffline,
      ),
      RestoredConnectivityState() => _BannerStrip(
        color: theme.success,
        label: localizer.connectivityRestored,
      ),
    };
  }
}

class _BannerStrip extends StatelessWidget {
  const _BannerStrip({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider.of(context);

    return Material(
      color: color,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SizedBox(
            width: double.infinity,
            child: Semantics(
              liveRegion: true,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: themeProvider.textStyles.mediumBody12.copyWith(
                  color: themeProvider.theme.onStatus,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
