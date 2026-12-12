/// Decides per request whether it is logged; asked before every request, so a host gate must cache anything slow.
///
/// A gate that throws counts as closed.
abstract interface class RequestLogGate {
  /// Logs everything.
  const factory RequestLogGate.always() = _FixedRequestLogGate.open;

  /// Logs nothing.
  const factory RequestLogGate.never() = _FixedRequestLogGate.closed;

  Future<bool> isEnabled();
}

final class _FixedRequestLogGate implements RequestLogGate {
  const _FixedRequestLogGate.open() : _isEnabled = true;

  const _FixedRequestLogGate.closed() : _isEnabled = false;

  final bool _isEnabled;

  @override
  Future<bool> isEnabled() async => _isEnabled;
}
