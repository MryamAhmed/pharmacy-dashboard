import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../../../../domain/entities/pharmacy_entity.dart';
import '../cubit/pharmacy_datails_cubit.dart';
import 'information_widget.dart';
import 'pharmacy_document_widget.dart';

/// Body shown under the "Pharmacy" tab: the tapped [pharmacy]'s own details
/// plus its uploaded documents.
///
/// Values come from `GET Dashboard/pharmacies`. Empty values and rows the
/// API doesn't send yet (license) show `pharmacyDetailsEmptyValue` ("-").
class PharmacyInformationSectionWidget extends StatelessWidget {
  const PharmacyInformationSectionWidget({super.key, required this.pharmacy});

  final PharmacyEntity pharmacy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<PharmacyDetailsCubit>();
    final empty = l10n.pharmacyDetailsEmptyValue;
    // Treat null and "" the same so the row shows "-" instead of blank.
    String orEmpty(String? value) =>
        (value == null || value.isEmpty) ? empty : value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      key: const Key(TestKeys.pharmacyDetailsPharmacySection),
      children: [
        InformationWidget(
          title: context.l10n.pharmacyDetailsPhone,
          value: orEmpty(pharmacy.pharmacyPhoneNumber),
        ),
        // License fields are not in the pharmacies response yet.
        InformationWidget(
          title: context.l10n.pharmacyDetailsLicenseExpiry,
          value: empty,
        ),
        InformationWidget(
          title: context.l10n.pharmacyDetailsLicenseNo,
          value: empty,
        ),
        InformationWidget(
          title: context.l10n.pharmacyDetailsIndustry,
          value: orEmpty(pharmacy.industry),
        ),
        InformationWidget(
          title: context.l10n.pharmacyDetailsOwnerName,
          value: orEmpty(pharmacy.ownerName),
        ),
        InformationWidget(
          title: context.l10n.pharmacyDetailsWebsite,
          value: orEmpty(pharmacy.website),
        ),
        AppText(
          key: const ValueKey(TestKeys.pharmacyDetailsPhoneNumberValue),
          text: context.l10n.pharmacyDetailsDocumentsUploaded,
          style: AppTextStyles.bold14,
          textAlign: TextAlign.start,
        ),
        const Gap(AppSpace.s12),
        // Always listed (as in the design). Each opens the dummy PDF until
        // the backend sends real files — see PharmacyDetailsCubit.openDocument.
        PharmacyDocumentWidget(
          key: const ValueKey('${TestKeys.pharmacyDetailsDocumentCard}_taxCard'),
          name: l10n.pharmacyDetailsTaxCard,
          onViewPressed: () =>
              cubit.openDocument(l10n.pharmacyDetailsTaxCard),
        ),
        const Gap(AppSpace.s8),
        PharmacyDocumentWidget(
          key: const ValueKey('${TestKeys.pharmacyDetailsDocumentCard}_license'),
          name: l10n.pharmacyDetailsPharmacyLicense,
          onViewPressed: () =>
              cubit.openDocument(l10n.pharmacyDetailsPharmacyLicense),
        ),
      ],
    );
  }
}
