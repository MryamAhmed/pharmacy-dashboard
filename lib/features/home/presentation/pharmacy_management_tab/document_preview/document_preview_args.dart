/// What the document preview screen shows — passed as the
/// `documentPreview` route's `extra`.
class DocumentPreviewArgs {
  const DocumentPreviewArgs({required this.title, required this.source});

  /// Shown in the app bar, e.g. "Tax Card".
  final String title;

  /// The document the backend sent:
  /// - a `data:application/pdf;base64,...` URI — a PDF, or
  /// - a `data:image/...;base64,...` URI / http(s) link — an image. The
  ///   backend already sends images this way (`logo`, `taxCard`).
  final String source;

  /// True when [source] should open in the PDF viewer; everything else is
  /// shown as an image.
  ///
  /// NOTE: an http(s) link to a `.pdf` also counts as PDF, but the PDF viewer
  /// can only open `data:` URIs, so that case shows the error message until
  /// downloading is added.
  bool get isPdf {
    final lower = source.toLowerCase();
    return lower.startsWith('data:application/pdf') ||
        lower.split('?').first.endsWith('.pdf');
  }
}
