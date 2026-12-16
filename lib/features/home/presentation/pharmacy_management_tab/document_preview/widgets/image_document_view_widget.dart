import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../shared/presentation/widgets/app_cached_image.dart';

/// Pinch-to-zoom / pan viewer for an image document (a `data:image/...`
/// URI or an http(s) link), e.g. the pharmacy's tax card.
///
/// Uses [AppCachedImage], which already handles both base64 and network
/// images and shows its own placeholder when the image can't be loaded.
class ImageDocumentViewWidget extends StatelessWidget {
  const ImageDocumentViewWidget({super.key, required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      minScale: 1,
      maxScale: 5,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppPaddings.p8),
          // `contain` shows the whole document instead of cropping it.
          child: AppCachedImage(imageUrl: source, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
