import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/app_status.dart';
import '../domain/pet.dart';

const _labels = {
  'unknown': 'Not sure',
  'exact': 'I know the birthday',
  'estimated': 'Estimate the age',
  'intact': 'Not spayed or neutered',
  'spayed_neutered': 'Spayed or neutered',
  'none': 'No pedigree',
  'owner_records': 'My own records',
  'registry': 'Registry or kennel club',
  'registration_id': 'Registration number',
  'family_history': 'Known hereditary conditions or family history',
  'previous_breeding': 'Previous breeding history',
  'reproductive_status': 'Reproductive status',
  'pedigree_source': 'Pedigree source',
  'socialization': 'Experience around other animals',
  'comfortable_with': 'Comfortable with',
  'side_by_side': 'Side by side',
  'meeting_radius_km': 'How far you’ll travel (km)',
  'handling_notes': 'Triggers or handling notes',
  'veterinary_clearance': 'Veterinary clearance',
  'owner_provided': 'Owner provided',
  'submitted': 'Verification pending',
  'under_review': 'Under review',
  'rejected': 'Not verified',
  'expired': 'Verification expired',
  'revoked': 'Verification revoked',
  'photos': 'A photo',
  'sex': 'Sex',
  'size_category': 'Size',
  'city_or_service_area': 'City or area',
  'temperament_tags': 'Temperament',
  'bio': 'Short description',
  'modes': 'At least one mode',
};

String petLabel(String key) {
  if (_labels[key] case final label?) return label;
  final text = key.replaceAll('_', ' ');
  return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

String? petAge(Pet pet, [DateTime? now]) {
  return ageLabel(pet.ageInMonths(now ?? DateTime.now()), pet.ageConfidence);
}

String? ageLabel(int? months, String? confidence) {
  if (months == null) return null;
  final years = months ~/ 12;
  final text = years == 0
      ? '$months ${months == 1 ? 'month' : 'months'}'
      : '$years ${years == 1 ? 'year' : 'years'}';
  return confidence == 'estimated' ? 'About $text' : text;
}

String petSummary(Pet pet) => [
  pet.breedName ?? pet.speciesName,
  petAge(pet),
  if (pet.sex case final sex? when sex != 'unknown') petLabel(sex),
].nonNulls.join(' · ');

extension PetModeUi on PetMode {
  String get label => petLabel(name);

  String get description => switch (this) {
    PetMode.breeding =>
      'Find potential breeding partners and review their records. '
          'A veterinarian should guide any decision.',
    PetMode.playdate => 'Meet nearby pets for supervised play.',
    PetMode.companion => 'Find calm companionship with gradual introductions.',
  };

  IconData get icon => switch (this) {
    PetMode.breeding => Icons.health_and_safety_outlined,
    PetMode.playdate => Icons.sports_baseball_outlined,
    PetMode.companion => Icons.wb_sunny_outlined,
  };

  AppTone get tone => switch (this) {
    PetMode.breeding => AppTone.brand,
    PetMode.playdate => AppTone.accent,
    PetMode.companion => AppTone.warm,
  };

  ModeStyle get style => switch (this) {
    PetMode.breeding => ModeStyle.calm,
    PetMode.playdate => ModeStyle.lively,
    PetMode.companion => ModeStyle.warm,
  };
}

extension PetStatusUi on PetStatus {
  String get label => switch (this) {
    PetStatus.draft => 'Draft',
    PetStatus.active => 'Active',
    PetStatus.paused => 'Paused',
    PetStatus.suspended => 'Suspended',
  };

  AppTone get tone => switch (this) {
    PetStatus.draft => AppTone.warning,
    PetStatus.active => AppTone.success,
    PetStatus.paused => AppTone.neutral,
    PetStatus.suspended => AppTone.danger,
  };

  IconData get icon => switch (this) {
    PetStatus.draft => Icons.edit_note_rounded,
    PetStatus.active => Icons.check_circle_outline_rounded,
    PetStatus.paused => Icons.pause_circle_outline_rounded,
    PetStatus.suspended => Icons.block_rounded,
  };
}
