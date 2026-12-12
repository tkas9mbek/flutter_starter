import 'dart:async';

import 'package:starter_toolkit/utils/bloc/refreshable_bloc.dart';

/// Raises `refreshing` on every bloc, awaits [onRefresh], then completes once each bloc has lowered it again.
/// Rethrows what [onRefresh] throws; either way no bloc is left `refreshing` afterwards.
Future<void> refreshBlocs(
  List<RefreshableBloc> blocs,
  Future<void> Function() onRefresh,
) async {
  for (final bloc in blocs) {
    bloc.refreshing = true;
  }

  final subscriptions = <StreamSubscription<bool>>[];
  try {
    await onRefresh();

    final completer = Completer<void>();
    void completeWhenIdle() {
      if (blocs.every((bloc) => !bloc.refreshing) && !completer.isCompleted) {
        completer.complete();
      }
    }

    for (final bloc in blocs) {
      final subscription = bloc.refreshingStream.listen(
        (_) => completeWhenIdle(),
        // A bloc disposed mid-refresh closes its stream without lowering the flag, which would hang the spinner.
        onDone: () {
          bloc.refreshing = false;
          completeWhenIdle();
        },
      );
      subscriptions.add(subscription);
    }
    completeWhenIdle();

    await completer.future;
  } finally {
    // Not awaited: a broadcast cancel returns a root-zone future, which never resolves under a test's fake async.
    for (final subscription in subscriptions) {
      unawaited(subscription.cancel());
    }
    for (final bloc in blocs.where((bloc) => bloc.refreshing)) {
      bloc.refreshing = false;
    }
  }
}
