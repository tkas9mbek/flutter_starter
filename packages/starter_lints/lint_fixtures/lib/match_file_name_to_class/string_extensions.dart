// Good: an extension-only file has no class to match.
extension StringCasing on String {
  String get shout => toUpperCase();
}

String whisper(String text) => text.toLowerCase();
