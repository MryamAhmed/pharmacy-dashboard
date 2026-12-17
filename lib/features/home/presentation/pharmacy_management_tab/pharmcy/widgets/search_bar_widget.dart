import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_text_field.dart';
import '../cubit/pharmacy_cubit.dart';

/// Search box on the Pharmacy Management tab. Every keystroke goes to
/// [PharmacyCubit.search], which filters the loaded list by pharmacy/owner
/// name (together with the selected status chip).
///
/// Stateful only to own the [TextEditingController] — creating one inside
/// `build` would reset the text and cursor on every rebuild.
class SearchBarWidget extends StatefulWidget {
  const SearchBarWidget({super.key});

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      fieldKey: const Key(TestKeys.pharmacySearchField),
      controller: _controller,
      labelStyle: AppTextStyles.medium12,
      hintText: context.l10n.searchHint,
      textInputAction: TextInputAction.search,
      // Figma: white field background (theme default is transparent-ish).
      fillColor: AppColors.textWhite,
      onChanged: context.read<PharmacyCubit>().search,
    );
  }
}
