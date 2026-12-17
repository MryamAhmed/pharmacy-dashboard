import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_text_field.dart';
import '../cubit/doctors_cubit.dart';

/// Search box on the Users tab. Every keystroke goes to
/// [DoctorsCubit.search], which filters the loaded list by name.
///
/// Stateful only to own the [TextEditingController] — creating one inside
/// `build` would reset the text and cursor on every rebuild.
class DoctorsSearchBarWidget extends StatefulWidget {
  const DoctorsSearchBarWidget({super.key});

  @override
  State<DoctorsSearchBarWidget> createState() => _DoctorsSearchBarWidgetState();
}

class _DoctorsSearchBarWidgetState extends State<DoctorsSearchBarWidget> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      fieldKey: const Key(TestKeys.doctorsSearchField),
      controller: _controller,
      labelStyle: AppTextStyles.medium12,
      hintText: context.l10n.searchHint,
      textInputAction: TextInputAction.search,
      // Figma: white field background.
      fillColor: AppColors.textWhite,
      onChanged: context.read<DoctorsCubit>().search,
    );
  }
}
