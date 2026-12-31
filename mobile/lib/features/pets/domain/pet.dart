import 'package:freezed_annotation/freezed_annotation.dart';

part 'pet.freezed.dart';

enum PetMode { breeding, playdate, companion }

enum PetStatus { draft, active, paused, suspended }

@freezed
abstract class PetPhoto with _$PetPhoto {
  const factory PetPhoto({
    required String id,
    required String url,
    required String thumbnailUrl,
    required String moderationStatus,
  }) = _PetPhoto;
}

@freezed
abstract class PetModeSettings with _$PetModeSettings {
  const factory PetModeSettings({
    required PetMode mode,
    required bool isActive,
    @Default(false) bool shareDetails,
    @Default({}) Map<String, Object?> details,
  }) = _PetModeSettings;
}

typedef RecordDocument = ({String id, String url});
typedef RecordReview = ({
  String? scope,
  String? reason,
  DateTime? decidedAt,
  DateTime? expiresAt,
});

const maxRecordDocuments = 3;

@freezed
abstract class HealthRecord with _$HealthRecord {
  const HealthRecord._();

  const factory HealthRecord({
    @Default('') String id,
    required String type,
    required String name,
    DateTime? recordedOn,
    String? issuer,
    String? notes,
    @Default('owner_provided') String source,
    @Default('not_submitted') String verification,
    @Default(false) bool shared,
    @Default([]) List<RecordDocument> documents,
    RecordReview? review,
  }) = _HealthRecord;

  bool get isVerified => source == 'professionally_verified';
  bool get inReview =>
      verification == 'submitted' || verification == 'under_review';

  /// Changing the record now would discard an open or approved review.
  bool get losesReview => inReview || isVerified;
  bool get canRequestReview => documents.isNotEmpty && !losesReview;
}

@freezed
abstract class Pet with _$Pet {
  const Pet._();

  const factory Pet({
    @Default('') String id,
    @Default('') String name,
    int? speciesId,
    String? speciesName,
    int? breedId,
    String? breedName,
    String? sex,
    DateTime? dateOfBirth,
    String? ageConfidence,
    String? size,
    String? city,
    @Default(false) bool hasLocation,
    @Default([]) List<String> temperament,
    String? activity,
    String? bio,
    @Default(PetStatus.draft) PetStatus status,
    @Default(0) int completeness,
    @Default([]) List<String> missingFields,
    @Default([]) List<PetPhoto> photos,
    @Default([]) List<PetModeSettings> modes,
    @Default([]) List<HealthRecord> healthRecords,
  }) = _Pet;

  bool get isNew => id.isEmpty;
  bool get isComplete => !isNew && missingFields.isEmpty;

  List<PetMode> get activeModes => status != PetStatus.active
      ? const []
      : [
          for (final m in modes)
            if (m.isActive) m.mode,
        ];

  PetModeSettings? modeSettings(PetMode mode) =>
      modes.where((m) => m.mode == mode).firstOrNull;

  int? ageInMonths(DateTime now) {
    final dob = dateOfBirth;
    if (dob == null) return null;
    final months =
        (now.year - dob.year) * 12 +
        now.month -
        dob.month -
        (now.day < dob.day ? 1 : 0);
    return months < 0 ? 0 : months;
  }
}

DateTime birthDateFromAge(int months, DateTime now) {
  final target = DateTime(now.year, now.month - months);
  final lastDay = DateTime(target.year, target.month + 1, 0).day;
  return DateTime(target.year, target.month, now.day.clamp(1, lastDay));
}
