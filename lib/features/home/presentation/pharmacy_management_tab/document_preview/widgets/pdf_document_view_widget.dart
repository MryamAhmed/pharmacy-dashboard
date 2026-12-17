import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_loading_widget.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';

/// Scrollable, pinch-to-zoom PDF viewer (pdfx `PdfViewPinch`) for a
/// `data:application/pdf;base64,...` URI.
///
/// Stateful only to own the [PdfControllerPinch]: it must be created once
/// (not on every build) and disposed when the page closes.
class PdfDocumentViewWidget extends StatefulWidget {
  const PdfDocumentViewWidget({super.key, required this.source});

  final String source;

  @override
  State<PdfDocumentViewWidget> createState() => _PdfDocumentViewWidgetState();
}

class _PdfDocumentViewWidgetState extends State<PdfDocumentViewWidget> {
  late final PdfControllerPinch _controller = PdfControllerPinch(
    document: _openDocument(widget.source),
  );

  /// A `data:` URI (base64 from the backend) is decoded to bytes. Anything
  /// else (e.g. an http link to a PDF) can't be opened yet, so it fails and
  /// the viewer shows its error message.
  static Future<PdfDocument> _openDocument(String source) {
    if (source.startsWith('data:')) {
      // Truncated / invalid base64 throws here — turn it into a failed
      // future so the viewer's errorBuilder shows the message.
      try {
        return PdfDocument.openData(UriData.parse(source).contentAsBytes());
      } catch (e) {
        return Future.error(e);
      }
    }
    return Future.error(
      const FormatException('Only data: URI PDFs can be opened'),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PdfViewPinch(
      controller: _controller,
      padding: AppPaddings.p8,
      builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
        options: const DefaultBuilderOptions(),
        documentLoaderBuilder: (_) => const AppLoadingWidget(),
        pageLoaderBuilder: (_) => const AppLoadingWidget(),
        // Corrupt / unsupported file → message instead of a blank page.
        errorBuilder: (context, _) => Center(
          child: AppText(
            key: const Key(TestKeys.documentPreviewError),
            text: context.l10n.documentPreviewError,
            style: AppTextStyles.regular12Hintstyle,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
