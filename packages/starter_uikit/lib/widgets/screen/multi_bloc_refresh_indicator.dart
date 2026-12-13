import 'package:flutter/material.dart';
import 'package:starter_toolkit/utils/bloc/refresh_blocs.dart';
import 'package:starter_toolkit/utils/bloc/refreshable_bloc.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

/// Pull-to-refresh over several BLoCs: runs [refreshBlocs] with [blocs] and
/// [onRefresh], and keeps the spinner until every bloc stops refreshing or is
/// disposed. Flat `accent` on `surface` unless [color]/[backgroundColor] set.
class MultiBlocRefreshIndicator extends StatefulWidget {
  const MultiBlocRefreshIndicator({
    required this.child,
    required this.blocs,
    required this.onRefresh,
    this.displacement = 60,
    this.edgeOffset = 0,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    this.triggerMode = RefreshIndicatorTriggerMode.onEdge,
    this.color,
    this.backgroundColor,
    super.key,
  });

  final Widget child;
  final List<RefreshableBloc> blocs;
  final Future<void> Function() onRefresh;
  final double displacement;
  final double edgeOffset;
  final Color? color;
  final Color? backgroundColor;
  final ScrollNotificationPredicate notificationPredicate;
  final RefreshIndicatorTriggerMode triggerMode;

  @override
  State<MultiBlocRefreshIndicator> createState() =>
      _MultiBlocRefreshIndicatorState();
}

class _MultiBlocRefreshIndicatorState extends State<MultiBlocRefreshIndicator> {
  Future<void> handleRefresh() => refreshBlocs(widget.blocs, widget.onRefresh);

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return RefreshIndicator.adaptive(
      onRefresh: handleRefresh,
      displacement: widget.displacement,
      edgeOffset: widget.edgeOffset,
      color: widget.color ?? theme.accent,
      backgroundColor: widget.backgroundColor ?? theme.surface,
      elevation: 0,
      notificationPredicate: widget.notificationPredicate,
      triggerMode: widget.triggerMode,
      child: widget.child,
    );
  }
}
