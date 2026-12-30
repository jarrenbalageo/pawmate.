import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/media/private_image.dart';
import '../../../../core/widgets/app_status.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/form_parts.dart';
import '../../domain/pet.dart';
import '../../domain/pet_catalog.dart';
import '../bloc/pet_editor_cubit.dart';
import '../pet_labels.dart';
import 'editor_fields.dart';

const _gap = SizedBox(height: AppSpacing.md);

Widget _single(
  PetEditorCubit cubit,
  List<String> choices,
  String? value,
  Pet Function(Pet pet, String? value) apply,
) => ChoiceWrap(
  choices: choices,
  selected: {?value},
  labelOf: petLabel,
  onToggle: (c, on) => cubit.edit((p) => apply(p, on ? c : null)),
);

class BasicsStep extends StatelessWidget {
  const BasicsStep(this.state, {super.key});
  final PetEditorState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetEditorCubit>();
    final photos = state.draft.photos;
    final max = state.catalog!.maxPhotos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoundField(
          label: 'Pet name',
          value: state.draft.name,
          maxLength: 80,
          onChanged: (v) => cubit.edit((p) => p.copyWith(name: v)),
        ),
        const SizedBox(height: AppSpacing.lg),
        FormSection(
          title: 'Photos',
          note:
              'Add up to $max. New photos are reviewed before other owners see them.',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (i, photo) in photos.indexed)
                _PhotoTile(
                  photo: photo,
                  index: i,
                  onRemove: state.busy
                      ? null
                      : () => cubit.removePhoto(photo.id),
                ),
              if (photos.length < max)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 104,
                    minHeight: 104,
                  ),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                    ),
                    onPressed: state.busy ? null : cubit.addPhoto,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_a_photo_outlined),
                        Text('Add photo', textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.photo, required this.index, this.onRemove});
  final PetPhoto photo;
  final int index;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 104,
    child: Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: SizedBox.square(
            dimension: 104,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PrivateImage(
                  path: photo.thumbnailUrl,
                  label: 'Photo ${index + 1}',
                ),
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: IconButton.filled(
                    tooltip: 'Remove photo ${index + 1}',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.textPrimary,
                    ),
                    iconSize: 18,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: onRemove,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (photo.moderationStatus != 'approved')
          Text(
            photo.moderationStatus == 'rejected' ? 'Not approved' : 'In review',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    ),
  );
}

class BreedStep extends StatelessWidget {
  const BreedStep(this.state, {super.key});
  final PetEditorState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetEditorCubit>();
    final catalog = state.catalog!;
    final pet = state.draft;
    if (catalog.species.isEmpty) {
      return const AppBanner(
        message: 'No species are available yet. You can finish this later.',
      );
    }
    final breeds = catalog.breedsOf(pet.speciesId);
    final custom = pet.breedId == null && pet.breedName != null;

    void choose(int? id, String? name) =>
        cubit.edit((p) => p.copyWith(breedId: id, breedName: name));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSection(
          title: 'Species',
          child: ChoiceWrap(
            choices: [for (final s in catalog.species) '${s.id}'],
            selected: {'${pet.speciesId}'},
            labelOf: (id) =>
                catalog.species.firstWhere((s) => '${s.id}' == id).name,
            onToggle: (id, on) {
              if (!on) return;
              final s = catalog.species.firstWhere((s) => '${s.id}' == id);
              cubit.edit(
                (p) => p.copyWith(
                  speciesId: s.id,
                  speciesName: s.name,
                  breedId: null,
                  breedName: null,
                ),
              );
            },
          ),
        ),
        if (pet.speciesId != null)
          FormSection(
            title: 'Breed',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final b in breeds)
                      AppChoiceChip(
                        label: b.name,
                        selected: pet.breedId == b.id,
                        onSelected: (_) => choose(b.id, b.name),
                      ),
                    for (final name in const ['Mixed breed', 'Unknown'])
                      AppChoiceChip(
                        label: name,
                        selected: custom && pet.breedName == name,
                        onSelected: (_) => choose(null, name),
                      ),
                    AppChoiceChip(
                      label: 'Other',
                      selected: custom && !_presets.contains(pet.breedName),
                      onSelected: (_) => choose(null, ''),
                    ),
                  ],
                ),
                if (custom && !_presets.contains(pet.breedName)) ...[
                  _gap,
                  BoundField(
                    label: 'Breed name',
                    value: pet.breedName,
                    onChanged: (v) => choose(null, v),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  static const _presets = {'Mixed breed', 'Unknown'};
}

class AgeStep extends StatelessWidget {
  const AgeStep(this.state, {super.key});
  final PetEditorState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetEditorCubit>();
    final catalog = state.catalog!;
    final pet = state.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSection(
          title: 'Age',
          note: 'An estimate is fine. Choose “Not sure” if you don’t know.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceWrap(
                choices: catalog.choices('age_confidence'),
                selected: {?pet.ageConfidence},
                labelOf: petLabel,
                onToggle: (c, on) {
                  if (!on) return;
                  cubit.edit(
                    (p) => p.copyWith(
                      ageConfidence: c,
                      dateOfBirth: c == 'unknown' ? null : p.dateOfBirth,
                    ),
                  );
                },
              ),
              _gap,
              if (pet.ageConfidence == 'exact')
                DateField(
                  label: 'Choose birthday',
                  value: pet.dateOfBirth,
                  onChanged: (d) =>
                      cubit.edit((p) => p.copyWith(dateOfBirth: d)),
                ),
              if (pet.ageConfidence == 'estimated')
                _AgeEstimate(
                  months: pet.ageInMonths(DateTime.now()),
                  onChanged: (m) => cubit.edit(
                    (p) => p.copyWith(
                      dateOfBirth: m == null
                          ? null
                          : birthDateFromAge(m, DateTime.now()),
                    ),
                  ),
                ),
            ],
          ),
        ),
        FormSection(
          title: 'Sex',
          child: _single(
            cubit,
            catalog.choices('sex'),
            pet.sex,
            (p, v) => p.copyWith(sex: v),
          ),
        ),
      ],
    );
  }
}

class _AgeEstimate extends StatefulWidget {
  const _AgeEstimate({required this.months, required this.onChanged});
  final int? months;
  final ValueChanged<int?> onChanged;

  @override
  State<_AgeEstimate> createState() => _AgeEstimateState();
}

class _AgeEstimateState extends State<_AgeEstimate> {
  late String _years = widget.months == null ? '' : '${widget.months! ~/ 12}';
  late String _months = widget.months == null ? '' : '${widget.months! % 12}';

  void _update() {
    final y = int.tryParse(_years) ?? 0;
    final m = int.tryParse(_months) ?? 0;
    final total = y * 12 + m;
    widget.onChanged(total > 0 && total <= 40 * 12 ? total : null);
  }

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.md,
    children: [
      Expanded(
        child: BoundField(
          label: 'Years',
          value: _years,
          numeric: true,
          maxLength: 2,
          onChanged: (v) {
            _years = v;
            _update();
          },
        ),
      ),
      Expanded(
        child: BoundField(
          label: 'Months',
          value: _months,
          numeric: true,
          maxLength: 2,
          onChanged: (v) {
            _months = v;
            _update();
          },
        ),
      ),
    ],
  );
}

class TraitsStep extends StatelessWidget {
  const TraitsStep(this.state, {super.key});
  final PetEditorState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetEditorCubit>();
    final catalog = state.catalog!;
    final pet = state.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSection(
          title: 'Size',
          child: _single(
            cubit,
            catalog.choices('size_category'),
            pet.size,
            (p, v) => p.copyWith(size: v),
          ),
        ),
        FormSection(
          title: 'Temperament',
          note: 'Choose up to 5.',
          child: ChoiceWrap(
            choices: catalog.choices('temperament_tags'),
            selected: pet.temperament.toSet(),
            labelOf: petLabel,
            onToggle: (c, on) {
              if (on && pet.temperament.length >= 5) return;
              cubit.edit(
                (p) => p.copyWith(
                  temperament: on
                      ? [...p.temperament, c]
                      : p.temperament.where((t) => t != c).toList(),
                ),
              );
            },
          ),
        ),
        FormSection(
          title: 'Activity level',
          child: _single(
            cubit,
            catalog.choices('activity_level'),
            pet.activity,
            (p, v) => p.copyWith(activity: v),
          ),
        ),
        BoundField(
          label: 'Short description',
          value: pet.bio,
          maxLines: 5,
          maxLength: 500,
          onChanged: (v) => cubit.edit((p) => p.copyWith(bio: v)),
        ),
        _gap,
        BoundField(
          label: 'City or area',
          value: pet.city,
          onChanged: (v) => cubit.edit((p) => p.copyWith(city: v)),
        ),
      ],
    );
  }
}

class ModesStep extends StatelessWidget {
  const ModesStep(this.state, {super.key});
  final PetEditorState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetEditorCubit>();
    return FormSection(
      title: 'Where should ${state.draft.name} appear?',
      note: 'Each mode is separate. You can pause any of them later.',
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          for (final mode in PetMode.values)
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              color: state.draft.modeSettings(mode) == null
                  ? null
                  : mode.tone.background,
              child: CheckboxListTile(
                value: state.draft.modeSettings(mode) != null,
                onChanged: state.busy
                    ? null
                    : (on) => cubit.toggleMode(mode, on ?? false),
                secondary: Icon(mode.icon, color: mode.tone.foreground),
                title: Text(mode.label, style: AppTypography.h3),
                subtitle: Text(
                  mode.description,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondaryStrong,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class DetailsStep extends StatelessWidget {
  const DetailsStep(this.state, {super.key});
  final PetEditorState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetEditorCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppBanner(
          message: 'These details are optional and private until you share them. Written answers always stay private. A spayed or neutered pet is always left out of breeding results.',
        ),
        for (final m in state.saved.modes) ...[
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppStatusChip(
              label: m.mode.label,
              tone: m.mode.tone,
              icon: m.mode.icon,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Share ${m.mode.label.toLowerCase()} details'),
            value: m.shareDetails,
            onChanged: state.busy
                ? null
                : (on) => cubit.shareDetails(m.mode, on),
          ),
          _gap,
          for (final field in state.catalog!.details[m.mode] ?? <DetailField>[])
            KeyedSubtree(
              key: ValueKey('${m.mode.name}.${field.key}'),
              child: _field(
                field,
                state.details[m.mode]?[field.key],
                (v) => cubit.editDetail(m.mode, field.key, v),
              ),
            ),
        ],
      ],
    );
  }

  Widget _field(DetailField field, Object? value, ValueChanged<Object?> set) {
    final label = petLabel(field.key);
    switch (field) {
      case ChoiceField(:final choices, :final multiple):
        final selected = switch (value) {
          final List<dynamic> list => list.cast<String>().toSet(),
          final String s => {s},
          _ => <String>{},
        };
        return FormSection(
          title: label,
          child: ChoiceWrap(
            choices: choices,
            selected: selected,
            labelOf: petLabel,
            onToggle: (c, on) => set(
              multiple
                  ? (on ? {...selected, c} : ({...selected}..remove(c)))
                        .toList()
                  : (on ? c : null),
            ),
          ),
        );
      case NumberField():
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: BoundField(
            label: label,
            value: value?.toString(),
            numeric: true,
            maxLength: 3,
            onChanged: (v) => set(int.tryParse(v)),
          ),
        );
      case TextFieldSpec():
        final short = field.key == 'registration_id';
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: BoundField(
            label: label,
            value: value as String?,
            maxLines: short ? 1 : 4,
            maxLength: 500,
            onChanged: set,
          ),
        );
    }
  }
}
