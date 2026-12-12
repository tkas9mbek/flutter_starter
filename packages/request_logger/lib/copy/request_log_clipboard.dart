/// Where copy actions put their text; the default is the system clipboard, tests pass a fake.
abstract interface class RequestLogClipboard {
  Future<void> copy(String text);
}
