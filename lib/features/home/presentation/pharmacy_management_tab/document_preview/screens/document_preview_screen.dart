import 'package:flutter/material.dart';

import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_scaffold.dart';
import '../document_preview_args.dart';
import '../widgets/image_document_view_widget.dart';
import '../widgets/pdf_document_view_widget.dart';

/// Full-screen preview opened by a document's "View" button on the pharmacy
/// details screen: a PDF opens in the PDF viewer, anything else (e.g. the
/// base64 tax-card image) in the image viewer. Both support pinch-to-zoom.
class DocumentPreviewScreen extends StatelessWidget {
  const DocumentPreviewScreen({required Key key, required this.args})
    : super(key: key);

  final DocumentPreviewArgs args;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      key: const Key(TestKeys.documentPreviewPage),
      backgroundColor: AppColors.screenBackground,
      showAppBar: true,
      showBackButton: true,
      appBarTitle: args.title,
      appBarTitleStyle: AppTextStyles.bold16,
      mobileBody: args.isPdf
          ? PdfDocumentViewWidget(source: args.source)
          : ImageDocumentViewWidget(source: args.source),
    );
  }
}
