part of 'link_preview_bloc.dart';

@freezed
sealed class LinkPreviewEvent with _$LinkPreviewEvent {
  const factory LinkPreviewEvent.requested(String url) =
      _RequestedLinkPreviewEvent;
}

@freezed
sealed class LinkPreviewState with _$LinkPreviewState {
  // No valid URL yet; the card shows nothing.
  const factory LinkPreviewState.idle() = IdleLinkPreviewState;

  const factory LinkPreviewState.loading() = LoadingLinkPreviewState;

  const factory LinkPreviewState.success(LinkPreview preview) =
      SuccessLinkPreviewState;

  const factory LinkPreviewState.failure(AppException exception) =
      FailureLinkPreviewState;
}
