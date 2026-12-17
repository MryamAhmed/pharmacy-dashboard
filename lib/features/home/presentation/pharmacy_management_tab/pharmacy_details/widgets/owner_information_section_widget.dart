import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/string_x.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../../../../domain/entities/pharmacy_entity.dart';
import '../cubit/pharmacy_datails_cubit.dart';
import 'information_widget.dart';
import 'pharmacy_document_widget.dart';

/// Body shown under the "Owner" tab, matching the design: owner name,
/// phone, university, faculty, specification, date of birth, gender — all
/// from `GET Dashboard/pharmacies` — plus the owner's national ID document.
/// Empty values show `pharmacyDetailsEmptyValue` ("-").
class OwnerInformationSectionWidget extends StatelessWidget {
  const OwnerInformationSectionWidget({super.key, required this.pharmacy});

  final PharmacyEntity pharmacy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<PharmacyDetailsCubit>();
    // Null when the backend sent no usable file → disabled View button.
    final nationalId = pharmacy.nationalIdDocument;
    final empty = l10n.pharmacyDetailsEmptyValue;
    // Treat null and "" the same so the row shows "-" instead of blank.
    String orEmpty(String? value) =>
        (value == null || value.isEmpty) ? empty : value;

    // Format the birth date when it parses as a date; otherwise show the
    // raw text (the API's date format hasn't been seen with a value yet).
    final birth = DateTime.tryParse(pharmacy.ownerDateOfBirth ?? '');
    final birthText = birth == null
        ? orEmpty(pharmacy.ownerDateOfBirth)
        : DateFormat.yMMMd(Localizations.localeOf(context).toString())
              .format(birth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      key: const Key(TestKeys.pharmacyDetailsOwnerSection),
      children: [
        InformationWidget(
          title: l10n.pharmacyDetailsOwnerName,
          value: orEmpty(pharmacy.ownerName),
        ),
        InformationWidget(
          title: l10n.pharmacyDetailsPhoneNumber,
          value: orEmpty(pharmacy.ownerPhoneNumber),
        ),
        InformationWidget(
          title: l10n.pharmacyDetailsUniversity,
          value: orEmpty(pharmacy.ownerUniversity),
        ),
        InformationWidget(
          title: l10n.pharmacyDetailsFaculty,
          value: orEmpty(pharmacy.ownerFaculty),
        ),
        InformationWidget(
          title: l10n.pharmacyDetailsSpecification,
          value: orEmpty(pharmacy.ownerSpecification),
        ),
        InformationWidget(
          title: l10n.pharmacyDetailsDateOfBirth,
          value: birthText,
        ),
        InformationWidget(
          title: l10n.pharmacyDetailsGender,
          value: orEmpty(pharmacy.ownerGender.genderLabel(context)),
        ),
        AppText(
          key: const ValueKey(TestKeys.pharmacyDetailsDocumentsTitle),
          text: l10n.pharmacyDetailsDocumentsUploaded,
          style: AppTextStyles.bold14,
          textAlign: TextAlign.start,
        ),
        const Gap(AppSpace.s12),
        // Opens `ownerNationalId` when it holds a file; otherwise the View
        // button is disabled.
        PharmacyDocumentWidget(
          key: const ValueKey(
            '${TestKeys.pharmacyDetailsDocumentCard}_ownerNationalId',
          ),
          name: l10n.pharmacyDetailsOwnerNationalIdDocument,
          onViewPressed: nationalId == null
              ? null
              : () => cubit.openDocument(
                  l10n.pharmacyDetailsOwnerNationalIdDocument,
                  source: nationalId,
                ),
        ),
      ],
    );
  }
}
