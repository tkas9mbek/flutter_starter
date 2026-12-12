import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note_rules.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

part 'link_preview_bloc.freezed.dart';
part 'link_preview_event_state.dart';

class LinkPreviewBloc extends Bloc<LinkPreviewEvent, LinkPreviewState> {
  LinkPreviewBloc(this._repository) : super(const LinkPreviewState.idle()) {
    on<_RequestedLinkPreviewEvent>(_onRequested, transformer: restartable());
  }

  final NoteRepository _repository;

  // Restartable: the user may edit the URL again before a preview arrives;
  // only the newest URL's preview is shown.
  Future<void> _onRequested(
    _RequestedLinkPreviewEvent event,
    Emitter<LinkPreviewState> emit,
  ) async {
    if (!NoteRules.isWebUrl(event.url)) {
      // Clears a stale preview; an idle card is left alone.
      if (state is! IdleLinkPreviewState) {
        emit(const LinkPreviewState.idle());
      }

      return;
    }

    emit(const LinkPreviewState.loading());

    try {
      final preview = await _repository.getLinkPreview(event.url.trim());
      if (emit.isDone) {
        return;
      }

      return emit(LinkPreviewState.loaded(preview));
    } on AppException catch (e) {
      if (emit.isDone) {
        return;
      }

      return emit(LinkPreviewState.failure(e));
    }
  }
}
