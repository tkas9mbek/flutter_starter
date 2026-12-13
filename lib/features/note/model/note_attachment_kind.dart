enum NoteAttachmentKind {
  photo(maxBytes: 10 * _megabyte),
  video(maxBytes: 50 * _megabyte),
  file(maxBytes: 20 * _megabyte),
  // A kind added on the backend later; never picked, so nothing fits.
  unknown(maxBytes: 0);

  const NoteAttachmentKind({required this.maxBytes});

  final int maxBytes;
}

const _megabyte = 1024 * 1024;
