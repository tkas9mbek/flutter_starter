/// Outcome of a captured call, derived by [RequestLogEntry.status].
enum RequestLogStatus {
  sending,
  success,
  clientError,
  serverError,
  failed,
  noInternet,
  cancelled;

  /// 1xx-3xx is a success, 4xx a client error, 5xx a server error, no code a failure.
  static RequestLogStatus ofHttpCode(int? code) => switch (code) {
    null => failed,
    < 400 => success,
    < 500 => clientError,
    _ => serverError,
  };

  bool get isPending => this == sending;

  /// A cancelled call counts as failed, as the list and details screens already show it.
  bool get isFailure =>
      this == clientError ||
      this == serverError ||
      this == failed ||
      this == noInternet ||
      this == cancelled;
}
