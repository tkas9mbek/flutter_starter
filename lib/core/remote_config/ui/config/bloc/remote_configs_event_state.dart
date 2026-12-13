part of 'remote_configs_bloc.dart';

@freezed
sealed class RemoteConfigsEvent with _$RemoteConfigsEvent {
  const factory RemoteConfigsEvent.requested() = _RequestedRemoteConfigsEvent;
  const factory RemoteConfigsEvent.refreshed() = _RefreshedRemoteConfigsEvent;
}

@freezed
sealed class RemoteConfigsState<T extends RemoteConfigEntry>
    with _$RemoteConfigsState<T> {
  const RemoteConfigsState._();

  const factory RemoteConfigsState.initial() = InitialRemoteConfigsState<T>;
  const factory RemoteConfigsState.loading() = LoadingRemoteConfigsState<T>;
  const factory RemoteConfigsState.success(T config) =
      SuccessRemoteConfigsState<T>;
  const factory RemoteConfigsState.failure(AppException exception) =
      FailureRemoteConfigsState<T>;

  bool get isLoading => this is LoadingRemoteConfigsState<T>;
}
