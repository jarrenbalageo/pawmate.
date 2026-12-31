import 'dart:async';
import 'dart:developer' as developer;

import 'package:geolocator/geolocator.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../core/network/api_client.dart';
import '../../pets/data/pet_mapper.dart';
import '../../pets/domain/pet.dart';
import '../domain/discovery.dart';

class ApiDiscoveryRepository implements DiscoveryRepository {
  ApiDiscoveryRepository(this._api);
  final ApiClient _api;

  @override
  Future<Result<DiscoveryPage>> search(String petId, PetMode mode, int page) =>
      _api.getPage(
        '/discovery?pet_id=$petId&mode=${mode.name}&page=$page',
        discoveryPageFromJson,
      );

  @override
  Future<Result<void>> saveFilters(
    String petId,
    PetMode mode,
    DiscoveryFilters f,
  ) => _api.send(
    'PUT',
    '/pets/$petId/modes/${mode.name}/preferences',
    (_) {},
    body: {
      'max_distance_km': f.maxDistanceKm,
      'min_age_months': f.minAgeMonths,
      'max_age_months': f.maxAgeMonths,
      'filters': {
        'breed_ids': f.breedIds.toList(),
        for (final c in f.choices.entries) c.key: c.value.toList(),
      },
    },
  );

  @override
  Future<Result<Pet>> saveLocation(String petId, Coordinates at) => _api.send(
    'PUT',
    '/pets/$petId/location',
    petFromJson,
    body: {'latitude': at.latitude, 'longitude': at.longitude},
  );
}

class DeviceLocationSource implements LocationSource {
  static const _denied = Err<Coordinates>(
    ValidationFailure(
      'Allow location access in your settings to find pets by distance.',
    ),
  );

  @override
  Future<Result<Coordinates>> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const Err(
          ValidationFailure('Turn on location services and try again.'),
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return _denied;
      }
      final p =
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 12),
            ),
          ).onError<TimeoutException>((e, _) async {
            // A cached fix is precise enough for kilometre-level matching.
            return await Geolocator.getLastKnownPosition() ?? (throw e);
          });
      // Coarsen on the device too, so exact coordinates never leave it.
      double coarse(double v) => (v * 100).round() / 100;
      return Ok((latitude: coarse(p.latitude), longitude: coarse(p.longitude)));
    } catch (e) {
      developer.log('Location failed: ${e.runtimeType}', name: 'location');
      return const Err(
        ValidationFailure('We couldn’t get your location. Try again.'),
      );
    }
  }
}

Iterable<Json> _list(Object? v) => (v as List).cast<Json>();
List<String> _strings(Object? v) => (v as List).cast<String>().toList();

DiscoveryPage discoveryPageFromJson(Json j) {
  final prefs = j['preferences'] as Json;
  final filters = Map.of(prefs['filters'] as Json);
  final breeds = (filters.remove('breed_ids') as List?) ?? const [];
  return (
    candidates: [for (final c in _list(j['data'])) candidateFromJson(c)],
    hasMore: (j['current_page'] as int) < (j['last_page'] as int),
    defaultDistanceKm: j['default_distance_km'] as int,
    filters: DiscoveryFilters(
      maxDistanceKm: prefs['max_distance_km'] as int?,
      minAgeMonths: prefs['min_age_months'] as int?,
      maxAgeMonths: prefs['max_age_months'] as int?,
      breedIds: breeds.cast<int>().toSet(),
      choices: filters.map((k, v) => MapEntry(k, _strings(v).toSet())),
    ),
  );
}

Candidate candidateFromJson(Json j) {
  final owner = j['owner'] as Json;
  final fit = j['compatibility'] as Json;
  return Candidate(
    id: j['id'] as String,
    name: j['name'] as String,
    species: j['species_name'] as String,
    breed: j['breed_name'] as String,
    sex: j['sex'] as String,
    ageMonths: j['age_months'] as int?,
    ageConfidence: j['age_confidence'] as String?,
    size: j['size_category'] as String,
    city: j['city_or_service_area'] as String,
    distanceKm: j['distance_km'] as int?,
    temperament: _strings(j['temperament_tags']),
    activity: j['activity_level'] as String,
    bio: j['bio'] as String,
    photos: [
      for (final p in _list(j['photos']))
        PetPhoto(
          id: p['id'] as String,
          url: p['url'] as String,
          thumbnailUrl: p['thumbnail_url'] as String,
          moderationStatus: 'approved',
        ),
    ],
    details: Map.of(j['details'] as Json),
    healthRecords: [
      for (final r in _list(j['health_records'])) recordFromJson(r),
    ],
    ownerName: owner['display_name'] as String,
    ownerVerified: owner['identity_verified'] as bool,
    fit: switch (fit['status']) {
      'profile_fit' => FitStatus.profileFit,
      'vet_review' => FitStatus.vetReview,
      _ => FitStatus.moreInfo,
    },
    factors: [
      for (final f in _list(fit['factors']))
        (
          label: f['label'] as String,
          detail: f['detail'] as String,
          outcome: FactorOutcome.values.byName(f['outcome'] as String),
        ),
    ],
    warnings: _strings(fit['warnings']),
    disclaimer: fit['disclaimer'] as String,
  );
}
