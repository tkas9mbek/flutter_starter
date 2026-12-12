import 'package:flutter/material.dart';
import 'package:starter_toolkit/utils/bloc/refresh_blocs.dart';
import 'package:starter_toolkit/utils/bloc/refreshable_bloc.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

/// Wraps [child] with a [RefreshIndicator] that coordinates multiple BLoCs.
///
/// On pull, runs [refreshBlocs] with [blocs] and [onRefresh] (dispatch the reload events there), so
/// the indicator stays visible until every bloc's refreshing state is false again or the bloc is
/// disposed. The spinner is a flat `accent` on `surface` disc unless [color]/[backgroundColor] are set.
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
