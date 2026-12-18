import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/account/domain/profile_repository.dart';
import 'package:starter/features/account/model/user.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

part 'user_bloc.freezed.dart';
part 'user_event_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc(this._profileRepository) : super(const UserState.initial()) {
    on<_RequestedUserEvent>(_onRequested);
    on<_UpdatedUserEvent>(_onUpdated);
  }

  final ProfileRepository _profileRepository;

  Future<void> _onRequested(
    _RequestedUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserState.loading());

    try {
      final user = await _profileRepository.getUserProfile();

      return emit(UserState.success(user));
    } on AppException catch (e) {
      return emit(UserState.failure(e));
    }
  }

  Future<void> _onUpdated(
    _UpdatedUserEvent event,
    Emitter<UserState> emit,
  ) async {
    return emit(UserState.success(event.user));
  }
}
