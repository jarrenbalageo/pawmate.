import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/result.dart';
import '../../pets/domain/pet.dart';

part 'discovery.freezed.dart';

enum FitStatus { profileFit, moreInfo, vetReview }

enum FactorOutcome { match, mismatch, unknown }

typedef FitFactor = ({String label, String detail, FactorOutcome outcome});
typedef Coordinates = ({double latitude, double longitude});

@freezed
abstract class Candidate with _$Candidate {
  const factory Candidate({
    required String id,
    required String name,
    required String species,
    required String breed,
    required String sex,
    int? ageMonths,
    String? ageConfidence,
    required String size,
    required String city,
    int? distanceKm,
    @Default([]) List<String> temperament,
    required String activity,
    required String bio,
    @Default([]) List<PetPhoto> photos,
    @Default({}) Map<String, Object?> details,
    @Default([]) List<HealthRecord> healthRecords,
    required String ownerName,
    @Default(false) bool ownerVerified,
    required FitStatus fit,
    @Default([]) List<FitFactor> factors,
    @Default([]) List<String> warnings,
    required String disclaimer,
  }) = _Candidate;
}

@freezed
abstract class DiscoveryFilters with _$DiscoveryFilters {
  const DiscoveryFilters._();

  const factory DiscoveryFilters({
    int? maxDistanceKm,
    int? minAgeMonths,
    int? maxAgeMonths,
    @Default({}) Set<int> breedIds,
    @Default({}) Map<String, Set<String>> choices,
  }) = _DiscoveryFilters;

  int get activeCount =>
      (maxDistanceKm == null ? 0 : 1) +
      (minAgeMonths == null && maxAgeMonths == null ? 0 : 1) +
      (breedIds.isEmpty ? 0 : 1) +
      choices.values.where((c) => c.isNotEmpty).length;
}

typedef DiscoveryPage = ({
  List<Candidate> candidates,
  bool hasMore,
  DiscoveryFilters filters,
  int defaultDistanceKm,
});

abstract interface class DiscoveryRepository {
  Future<Result<DiscoveryPage>> search(String petId, PetMode mode, int page);
  Future<Result<void>> saveFilters(
    String petId,
    PetMode mode,
    DiscoveryFilters filters,
  );
  Future<Result<Pet>> saveLocation(String petId, Coordinates at);
}

abstract interface class LocationSource {
  Future<Result<Coordinates>> current();
}
