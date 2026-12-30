import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/form_parts.dart';
import '../../pets/domain/pet.dart';
import '../../pets/domain/pet_catalog.dart';
import '../../pets/presentation/pet_labels.dart';
import '../domain/discovery.dart';

const _distances = [5, 10, 25, 50, 100, 200];
const _ages = <String, (int?, int?)>{
  'Under 1 year': (null, 11),
  '1–3 years': (12, 47),
  '4–7 years': (48, 95),
  '8+ years': (96, null),
};

class FilterSheet extends StatefulWidget {
  const FilterSheet({
    super.key,
    required this.initial,
    required this.pet,
    required this.mode,
    required this.catalog,
    required this.defaultDistanceKm,
    required this.onLocate,
  });

  final DiscoveryFilters initial;
  final Pet pet;
  final PetMode mode;
  final PetCatalog catalog;
  final int defaultDistanceKm;
  final VoidCallback onLocate;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late var _f = widget.initial;

  void _set(DiscoveryFilters f) => setState(() => _f = f);

  Set<T> _toggled<T>(Set<T> set, T v, bool on) =>
      on ? {...set, v} : ({...set}..remove(v));

  @override
  Widget build(BuildContext context) {
    final breeds = {
      for (final b in widget.catalog.breedsOf(widget.pet.speciesId))
        '${b.id}': b.name,
    };
    final choices = widget.catalog.filters[widget.mode] ?? const {};
    final locate = TextButton.icon(
      onPressed: () {
        Navigator.of(context).pop();
        widget.onLocate();
      },
      icon: const Icon(Icons.my_location_rounded),
      label: Text(
        widget.pet.hasLocation ? 'Update my location' : 'Use my location',
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSection(
          title: 'Distance',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.pet.hasLocation)
                ChoiceWrap(
                  choices: [for (final d in _distances) '$d'],
                  selected: {'${_f.maxDistanceKm ?? widget.defaultDistanceKm}'},
                  labelOf: (d) => '$d km',
                  onToggle: (d, on) {
                    final km = on ? int.parse(d) : null;
                    _set(
                      _f.copyWith(
                        maxDistanceKm: km == widget.defaultDistanceKm
                            ? null
                            : km,
                      ),
                    );
                  },
                ),
              locate,
            ],
          ),
        ),
        FormSection(
          title: 'Age',
          child: ChoiceWrap(
            choices: _ages.keys.toList(),
            selected: {
              for (final a in _ages.entries)
                if (a.value == (_f.minAgeMonths, _f.maxAgeMonths)) a.key,
            },
            labelOf: (a) => a,
            onToggle: (a, on) {
              final (min, max) = on ? _ages[a]! : (null, null);
              _set(_f.copyWith(minAgeMonths: min, maxAgeMonths: max));
            },
          ),
        ),
        for (final MapEntry(:key, :value) in choices.entries)
          FormSection(
            title: petLabel(key),
            child: ChoiceWrap(
              choices: value,
              selected: _f.choices[key] ?? const {},
              labelOf: petLabel,
              onToggle: (c, on) => _set(
                _f.copyWith(
                  choices: {
                    ..._f.choices,
                    key: _toggled(_f.choices[key] ?? const {}, c, on),
                  },
                ),
              ),
            ),
          ),
        if (breeds.isNotEmpty)
          FormSection(
            title: 'Breed',
            child: ChoiceWrap(
              choices: breeds.keys.toList(),
              selected: {for (final id in _f.breedIds) '$id'},
              labelOf: (id) => breeds[id]!,
              onToggle: (id, on) => _set(
                _f.copyWith(breedIds: _toggled(_f.breedIds, int.parse(id), on)),
              ),
            ),
          ),
        AppButton(
          label: 'Show results',
          onPressed: () => Navigator.of(context).pop(_f),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: 'Clear filters',
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(const DiscoveryFilters()),
        ),
      ],
    );
  }
}
