import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_parts.dart';
import '../../../authentication/presentation/bloc/session_cubit.dart';
import '../../../authentication/presentation/bloc/session_state.dart';
import '../../domain/pet.dart';
import '../bloc/pet_editor_cubit.dart';
import '../pet_labels.dart';
import 'editor_fields.dart';
import 'pet_widgets.dart';

class ReviewStep extends StatelessWidget {
  const ReviewStep(this.state, {super.key});
  final PetEditorState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetEditorCubit>();
    final pet = state.saved;
    final session = context.watch<SessionCubit>().state;
    final consented = session is SignedIn && session.user.healthConsentGranted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSection(
          title: 'Health records',
          note: 'Optional and private until you share them. Sharing shows the name, type, and date. Notes and issuer stay private.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final r in pet.healthRecords)
                HealthRecordTile(
                  r,
                  showSharing: consented || r.shared,
                  onShare: state.busy
                      ? null
                      : (on) => cubit.shareRecord(r.id, on),
                  onRemove: state.busy
                      ? null
                      : () async {
                          final ok = await showAppConfirmDialog(
                            context,
                            title: 'Remove this record?',
                            message: '“${r.name}” will be deleted.',
                            confirmLabel: 'Remove',
                            destructive: true,
                          );
                          if (ok) await cubit.removeRecord(r.id);
                        },
                ),
              const SizedBox(height: AppSpacing.sm),
              if (consented)
                AppButton(
                  label: 'Add health record',
                  variant: AppButtonVariant.secondary,
                  onPressed: state.busy
                      ? null
                      : () async {
                          final record = await showAppSheet<HealthRecord>(
                            context,
                            title: 'Add health record',
                            child: _RecordForm(
                              types: state.catalog!.choices('record_type'),
                            ),
                          );
                          if (record != null) await cubit.addRecord(record);
                        },
                )
              else
                const _HealthConsent(),
            ],
          ),
        ),
        FormSection(
          title: 'Profile review',
          note: 'A complete profile isn’t a health or breeding approval.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              PetCompleteness(pet),
              if (pet.missingFields.isEmpty)
                const AppBanner(
                  tone: AppTone.success,
                  message: 'All required details are filled in.',
                )
              else
                MissingFields(
                  fields: pet.missingFields,
                  onTap: (f) => cubit.goTo(PetStep.parse(f)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HealthConsent extends StatefulWidget {
  const _HealthConsent();

  @override
  State<_HealthConsent> createState() => _HealthConsentState();
}

class _HealthConsentState extends State<_HealthConsent> {
  bool _busy = false;

  Future<void> _grant() async {
    setState(() => _busy = true);
    final editor = context.read<PetEditorCubit>();
    final failure = await context.read<SessionCubit>().grantHealthConsent();
    if (failure != null) editor.reportFailure(failure);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      const AppBanner(
        message:
            'To store health records, we need your consent to process them. '
            'You can remove records at any time.',
      ),
      AppButton(
        label: 'I consent to storing health records',
        variant: AppButtonVariant.secondary,
        isLoading: _busy,
        onPressed: _grant,
      ),
    ],
  );
}

class _RecordForm extends StatefulWidget {
  const _RecordForm({required this.types});
  final List<String> types;

  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _issuer = TextEditingController();
  final _notes = TextEditingController();
  late String _type = widget.types.first;
  DateTime? _date;

  @override
  void dispose() {
    _name.dispose();
    _issuer.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      HealthRecord(
        type: _type,
        name: _name.text,
        recordedOn: _date,
        issuer: _issuer.text,
        notes: _notes.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        ChoiceWrap(
          choices: widget.types,
          selected: {_type},
          labelOf: petLabel,
          onToggle: (c, _) => setState(() => _type = c),
        ),
        AppTextField(
          label: 'Record name',
          controller: _name,
          maxLength: 160,
          validator: (v) =>
              (v ?? '').trim().isEmpty ? 'Enter a name for this record.' : null,
        ),
        DateField(
          label: 'Date (optional)',
          value: _date,
          onChanged: (d) => setState(() => _date = d),
        ),
        AppTextField(
          label: 'Clinic or lab (optional)',
          controller: _issuer,
          maxLength: 160,
        ),
        AppTextField(
          label: 'Notes (optional)',
          controller: _notes,
          maxLines: 3,
          maxLength: 1000,
        ),
        AppButton(label: 'Save record', onPressed: _submit),
      ],
    ),
  );
}
