/// What the document preview screen shows — passed as the
/// `documentPreview` route's `extra`.
class DocumentPreviewArgs {
  const DocumentPreviewArgs({required this.title, required this.source});

  /// Shown in the app bar, e.g. "Tax Card".
  final String title;

  /// Where the PDF comes from:
  /// - an asset path (`assets/...`) — the dummy PDF used until the backend
  ///   sends real documents, or
  /// - a `data:application/pdf;base64,...` URI — the format the backend
  ///   already uses for images (logo, tax card), so likely for PDFs too.
  final String source;
}
