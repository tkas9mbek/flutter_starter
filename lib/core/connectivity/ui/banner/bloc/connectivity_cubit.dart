import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/core/connectivity/domain/connectivity_repository.dart';

part 'connectivity_cubit.freezed.dart';

@freezed
sealed class ConnectivityState with _$ConnectivityState {
  const ConnectivityState._();

  const factory ConnectivityState.hidden() = HiddenConnectivityState;
  const factory ConnectivityState.offline() = OfflineConnectivityState;
  const factory ConnectivityState.restored() = RestoredConnectivityState;

  bool get isVisible => this is! HiddenConnectivityState;
}

/// Shows the offline banner while no transport is up, then "back online" for
/// [restoredDisplayDuration]. Being online from the start shows nothing.
class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit(ConnectivityRepository repository)
    : super(const ConnectivityState.hidden()) {
    _subscription = repository.onlineChanges.listen(
      _onOnlineChanged,
      onError: (_) => _showOffline(),
    );
  }

  static const restoredDisplayDuration = Duration(seconds: 3);

  late final StreamSubscription<bool> _subscription;
  Timer? _hideTimer;

  void _onOnlineChanged(bool isOnline) {
    if (!isOnline) {
      return _showOffline();
    }

    if (state is OfflineConnectivityState) {
      _showRestored();
    }
  }

  void _showOffline() {
    _hideTimer?.cancel();

    emit(const ConnectivityState.offline());
  }

  void _showRestored() {
    emit(const ConnectivityState.restored());

    _hideTimer = Timer(
      restoredDisplayDuration,
      () => emit(const ConnectivityState.hidden()),
    );
  }

  @override
  Future<void> close() async {
    _hideTimer?.cancel();
    await _subscription.cancel();

    return super.close();
  }
}
