// Good: outside a bloc folder or file a sealed *State is a model, not a BLoC state.
sealed class ReportState {}

class ReadyReportState extends ReportState {}
