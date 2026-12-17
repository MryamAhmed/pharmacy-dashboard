import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/string_x.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../../../../domain/entities/doctor_entity.dart';
import '../../../pharmacy_management_tab/pharmacy_details/widgets/information_widget.dart';
import 'doctor_details_text_card_widget.dart';

/// Body of the doctor details screen: personal rows, then the Work and
/// Skills sections — all from the tapped [doctor] (`GET Dashboard/Doctors`).
///
/// The design's Email, Joined and ID expiry rows are not shown: the API
/// doesn't send them. Empty values show "-".
class DoctorDetailsAboutWidget extends StatelessWidget {
  const DoctorDetailsAboutWidget({super.key, required this.doctor});

  final DoctorEntity doctor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final empty = l10n.pharmacyDetailsEmptyValue;
    // Treat null and "" the same so the row shows "-" instead of blank.
    String orEmpty(String? value) =>
        (value == null || value.isEmpty) ? empty : value;

    // The API date format isn't known yet: format it when it parses as a
    // date, otherwise show the raw text.
    final birth = DateTime.tryParse(doctor.dateOfBirth ?? '');
    final birthText = birth == null
        ? orEmpty(doctor.dateOfBirth)
        : DateFormat.yMMMd(Localizations.localeOf(context).toString())
              .format(birth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InformationWidget(
          title: l10n.doctorDetailsPhone,
          value: orEmpty(doctor.phoneNumber),
        ),
        InformationWidget(
          title: l10n.doctorDetailsIdNumber,
          value: orEmpty(doctor.idNumber),
        ),
        InformationWidget(
          title: l10n.doctorDetailsDateOfBirth,
          value: birthText,
        ),
        InformationWidget(
          title: l10n.doctorDetailsGender,
          value: orEmpty(doctor.gender.genderLabel(context)),
        ),
        InformationWidget(
          title: l10n.doctorDetailsNationality,
          value: orEmpty(doctor.nationality),
        ),
        InformationWidget(
          title: l10n.doctorDetailsWorkArea,
          value: orEmpty(doctor.preferredWorkArea),
        ),
        InformationWidget(
          title: l10n.doctorDetailsLanguages,
          value: doctor.languages.isEmpty
              ? empty
              : doctor.languages.join(', '),
        ),
        InformationWidget(
          title: l10n.doctorDetailsEducation,
          value: orEmpty(doctor.education),
        ),
        AppText(
          key: const ValueKey(TestKeys.doctorDetailsWorkTitle),
          text: l10n.doctorDetailsWork,
          style: AppTextStyles.bold14,
        ),
        const Gap(AppSpace.s8),
        // One card per experience entry; "-" when the list is empty.
        if (doctor.workExperience.isEmpty)
          DoctorDetailsTextCardWidget(text: empty)
        else
          for (final entry in doctor.workExperience)
            DoctorDetailsTextCardWidget(text: entry),
        const Gap(AppSpace.s8),
        AppText(
          key: const ValueKey(TestKeys.doctorDetailsSkillsTitle),
          text: l10n.doctorDetailsSkills,
          style: AppTextStyles.bold14,
        ),
        const Gap(AppSpace.s8),
        DoctorDetailsTextCardWidget(
          text: doctor.skills.isEmpty ? empty : doctor.skills.join(' · '),
        ),
      ],
    );
  }
}
