import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_loading_widget.dart';
import '../../../../../../shared/presentation/widgets/app_scaffold.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../document_preview_args.dart';

/// Full-screen PDF preview opened by a document's "View" button on the
/// pharmacy details screen. Pages scroll vertically and support
/// pinch-to-zoom (pdfx `PdfViewPinch`).
///
/// Stateful only to own the [PdfControllerPinch]: it must be created once
/// (not on every build) and disposed when the page closes.
class DocumentPreviewScreen extends StatefulWidget {
  const DocumentPreviewScreen({required Key key, required this.args})
    : super(key: key);

  final DocumentPreviewArgs args;

  @override
  State<DocumentPreviewScreen> createState() => _DocumentPreviewScreenState();
}

class _DocumentPreviewScreenState extends State<DocumentPreviewScreen> {
  late final PdfControllerPinch _controller = PdfControllerPinch(
    document: _openDocument(widget.args.source),
  );

  /// A `data:` URI (base64 from the backend) is decoded to bytes; anything
  /// else is treated as a bundled asset path (the dummy PDF).
  static Future<PdfDocument> _openDocument(String source) {
    if (source.startsWith('data:')) {
      return PdfDocument.openData(UriData.parse(source).contentAsBytes());
    }
    return PdfDocument.openAsset(source);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      key: const Key(TestKeys.documentPreviewPage),
      backgroundColor: AppColors.screenBackground,
      showAppBar: true,
      showBackButton: true,
      appBarTitle: widget.args.title,
      appBarTitleStyle: AppTextStyles.bold16,
      mobileBody: PdfViewPinch(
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
      ),
    );
  }
}
