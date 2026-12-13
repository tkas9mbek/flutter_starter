/// Configures the generated `ExceptionUiMapper` method of an annotated [AppException]; `canRetry` comes from the class.
/// Read by `utils/generators/generate_exception_mapper.dart`, which writes
/// `starter_uikit/lib/utils/mappers/exception_ui_mapper.dart`: rerun it after changing these keys.
class ExceptionUiConfig {
  const ExceptionUiConfig({
    required this.descriptionKey,
    this.titleKey,
    this.snackbarKey,
  });

  /// Localization key for the title.
  final String? titleKey;

  /// Localization key for the description.
  final String descriptionKey;

  /// Localization key for the snackbar; falls back to [descriptionKey] when null.
  final String? snackbarKey;
}
