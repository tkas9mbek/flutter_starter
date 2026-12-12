/// Rewrites sensitive fragments inside any stored text: header values,
/// string fields, plain bodies, URL paths.
final class LogValueMasker {
  const LogValueMasker({required this.pattern, required this.replace});

  /// `Bearer …` and `Basic …` credentials keep only their scheme. `Token` is
  /// left out: as a plain English word it would mask ordinary error text.
  factory LogValueMasker.bearerToken({required String placeholder}) =>
      LogValueMasker(
        pattern: RegExp(
          r'\b(Bearer|Basic)\s+[\w\-.~+/]+=*',
          caseSensitive: false,
        ),
        replace: (match) => '${match[1]} $placeholder',
      );

  /// A JWT anywhere in the text, e.g. inside a JSON string or a query value.
  factory LogValueMasker.jwt({required String placeholder}) => LogValueMasker(
    pattern: RegExp(r'\beyJ[\w-]+\.[\w-]+\.[\w-]*'),
    replace: (_) => placeholder,
  );

  final RegExp pattern;
  final String Function(Match match) replace;

  String mask(String text) => text.replaceAllMapped(pattern, replace);
}
