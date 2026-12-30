import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/media/private_image.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/form_parts.dart';
import '../../authentication/presentation/widgets/logout_button.dart';
import '../domain/owner_profile.dart';
import 'owner_profile_cubit.dart';

class OwnerProfileFormPage extends StatefulWidget {
  const OwnerProfileFormPage({super.key, this.initial});

  /// Null during first-time setup.
  final OwnerProfile? initial;

  @override
  State<OwnerProfileFormPage> createState() => _OwnerProfileFormPageState();
}

class _OwnerProfileFormPageState extends State<OwnerProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.displayName);
  late final _city = TextEditingController(text: widget.initial?.city);
  late var _precision = widget.initial?.precision ?? LocationPrecision.city;

  bool get _isSetup => widget.initial == null;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final base =
        widget.initial ?? const OwnerProfile(displayName: '', city: '');
    context.read<OwnerProfileCubit>().save(
      base.copyWith(
        displayName: _name.text,
        city: _city.text,
        precision: _precision,
      ),
    );
  }

  static String? _required(String? v, String message) =>
      (v ?? '').trim().length < 2 ? message : null;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OwnerProfileCubit>();
    return BlocConsumer<OwnerProfileCubit, OwnerProfileState>(
      listenWhen: (a, b) => !a.saved && b.saved,
      listener: (context, _) {
        if (_isSetup) {
          context.go(AppRoutes.myPets);
          context.push(AppRoutes.newPet);
        } else {
          context.pop();
        }
      },
      builder: (context, state) => AppPage(
        title: _isSetup ? 'Set up your profile' : 'Edit profile',
        actions: [
          FailureBanner(state.failure),
          AppButton(
            label: _isSetup ? 'Continue' : 'Save changes',
            isLoading: state.saving,
            onPressed: _save,
          ),
          if (_isSetup) const LogoutButton(),
        ],
        children: [
          _photo(state, cubit),
          const SizedBox(height: AppSpacing.lg),
          Form(
            key: _formKey,
            onChanged: cubit.clearFailure,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: Column(
              spacing: AppSpacing.md,
              children: [
                AppTextField(
                  label: 'Display name',
                  controller: _name,
                  maxLength: 80,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.nickname],
                  validator: (v) => _required(v, 'Enter a display name.'),
                ),
                AppTextField(
                  label: 'City or area',
                  controller: _city,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.addressCity],
                  validator: (v) => _required(v, 'Enter your city or area.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FormSection(
            title: 'What other owners see',
            note: 'Your exact address is never shown.',
            child: AppCard(
              padding: EdgeInsets.zero,
              child: RadioGroup<LocationPrecision>(
                groupValue: _precision,
                onChanged: (v) => setState(() => _precision = v!),
                child: const Column(
                  children: [
                    RadioListTile(
                      value: LocationPrecision.city,
                      title: Text('City or area only'),
                    ),
                    Divider(),
                    RadioListTile(
                      value: LocationPrecision.approximate,
                      title: Text('Approximate distance'),
                      subtitle: Text(
                        'A rounded distance, such as “about 5 km”',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photo(OwnerProfileState state, OwnerProfileCubit cubit) {
    final existing = state.removePhoto ? null : widget.initial?.photoUrl;
    final hasPhoto = state.newPhoto != null || existing != null;
    return Row(
      children: [
        ClipOval(
          child: SizedBox.square(
            dimension: 80,
            child: state.newPhoto != null
                ? Image.memory(
                    state.newPhoto!,
                    fit: BoxFit.cover,
                    semanticLabel: 'Your profile photo',
                    errorBuilder: (_, _, _) =>
                        const ColoredBox(color: AppColors.surfaceMuted),
                  )
                : PrivateImage(
                    path: existing,
                    label: 'Your profile photo',
                    fallback: Icons.person_outline_rounded,
                  ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton(
                onPressed: state.saving ? null : cubit.pickPhoto,
                child: Text(hasPhoto ? 'Change photo' : 'Add photo (optional)'),
              ),
              if (hasPhoto)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    textStyle: AppTypography.button,
                  ),
                  onPressed: state.saving ? null : cubit.removePhoto,
                  child: const Text('Remove photo'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
