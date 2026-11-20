import 'package:flutter/material.dart';

import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../../../../domain/entities/doctor_entity.dart';
import 'doctor_rating_item_widget.dart';

/// Body of the Rating tab: the [doctor]'s reviews from the same
/// `GET Dashboard/Doctors` item as the About tab — no extra API call, so
/// there is no loading or error state here.
class DoctorDetailsRatingWidget extends StatelessWidget {
  const DoctorDetailsRatingWidget({super.key, required this.doctor});

  final DoctorEntity doctor;

  @override
  Widget build(BuildContext context) {
    if (doctor.ratings.isEmpty) {
      return AppText(
        key: const Key(TestKeys.doctorRatingsEmpty),
        text: context.l10n.doctorRatingsEmpty,
        style: AppTextStyles.regular12Hintstyle,
        textAlign: TextAlign.center,
      );
    }
    // Plain Column (not ListView): it sits inside the page's
    // SingleChildScrollView, which already scrolls.
    return Column(
      children: [
        for (final rate in doctor.ratings) DoctorRatingItemWidget(rate: rate),
      ],
    );
  }
}
