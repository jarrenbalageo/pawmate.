import '../../../core/network/api_client.dart';
import '../domain/pet.dart';
import '../domain/pet_catalog.dart';

DateTime? _date(Object? v) => v == null ? null : DateTime.parse(v as String);
String? _dateOut(DateTime? d) => d?.toIso8601String().substring(0, 10);
String? _text(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
Iterable<Json> _list(Object? v) => (v as List).cast<Json>();
List<String> _strings(Object? v) => (v as List).cast<String>().toList();

Pet petFromJson(Json j) => Pet(
  id: j['id'] as String,
  name: j['name'] as String,
  speciesId: j['species_id'] as int?,
  speciesName: j['species_name'] as String?,
  breedId: j['breed_id'] as int?,
  breedName: j['breed_name'] as String?,
  sex: j['sex'] as String?,
  dateOfBirth: _date(j['date_of_birth']),
  ageConfidence: j['age_confidence'] as String?,
  size: j['size_category'] as String?,
  city: j['city_or_service_area'] as String?,
  hasLocation: j['has_location'] as bool? ?? false,
  temperament: _strings(j['temperament_tags']),
  activity: j['activity_level'] as String?,
  bio: j['bio'] as String?,
  status: PetStatus.values.byName(j['profile_status'] as String),
  completeness: j['completeness'] as int,
  missingFields: _strings(j['missing_fields']),
  photos: [
    for (final p in _list(j['photos']))
      PetPhoto(
        id: p['id'] as String,
        url: p['url'] as String,
        thumbnailUrl: p['thumbnail_url'] as String,
        moderationStatus: p['moderation_status'] as String,
      ),
  ],
  modes: [
    for (final m in _list(j['modes']))
      PetModeSettings(
        mode: PetMode.values.byName(m['mode'] as String),
        isActive: m['is_active'] as bool,
        shareDetails: m['share_details'] as bool? ?? false,
        details: Map.of(m['details'] as Json),
      ),
  ],
  healthRecords: [
    for (final r in _list(j['health_records'])) recordFromJson(r),
  ],
);

HealthRecord recordFromJson(Json r) => HealthRecord(
  id: r['id'] as String,
  type: r['record_type'] as String,
  name: r['name'] as String,
  recordedOn: _date(r['recorded_on']),
  issuer: r['issuer'] as String?,
  notes: r['notes'] as String?,
  source: r['source'] as String,
  verification: r['verification_status'] as String? ?? 'not_submitted',
  shared: r['share_summary'] as bool? ?? false,
  documents: [
    for (final d in _list(r['documents'] ?? const []))
      (id: d['id'] as String, url: d['url'] as String),
  ],
  review: switch (r['review']) {
    final Json v => (
      scope: v['scope'] as String?,
      reason: v['reason'] as String?,
      decidedAt: _date(v['decided_at'])?.toLocal(),
      expiresAt: _date(v['expires_at'])?.toLocal(),
    ),
    _ => null,
  },
);

Json petToJson(Pet p) => {
  'name': p.name.trim(),
  'species_id': p.speciesId,
  'breed_id': p.breedId,
  'breed_name': p.breedId == null ? _text(p.breedName) : null,
  'sex': p.sex,
  'date_of_birth': _dateOut(p.dateOfBirth),
  'age_confidence': p.ageConfidence,
  'size_category': p.size,
  'city_or_service_area': _text(p.city),
  'temperament_tags': p.temperament,
  'activity_level': p.activity,
  'bio': _text(p.bio),
};

Json recordToJson(HealthRecord r) => {
  'record_type': r.type,
  'name': r.name.trim(),
  'recorded_on': _dateOut(r.recordedOn),
  'issuer': _text(r.issuer),
  'notes': _text(r.notes),
};

DetailField _field(String key, Object? spec) => switch (spec) {
  final List<dynamic> choices => ChoiceField(key, _strings(choices)),
  {'multi': final List<dynamic> choices} => ChoiceField(
    key,
    _strings(choices),
    multiple: true,
  ),
  'int' => NumberField(key),
  _ => TextFieldSpec(key),
};

PetCatalog catalogFromJson(Json j) => PetCatalog(
  species: [
    for (final s in _list(j['species']))
      (
        id: s['id'] as int,
        name: s['name'] as String,
        breeds: [
          for (final b in _list(s['breeds']))
            (id: b['id'] as int, name: b['name'] as String),
        ],
      ),
  ],
  options: (j['options'] as Json).map((k, v) => MapEntry(k, _strings(v))),
  details: (j['details'] as Json).map(
    (mode, fields) => MapEntry(PetMode.values.byName(mode), [
      for (final f in (fields as Json).entries) _field(f.key, f.value),
    ]),
  ),
  maxPhotos: j['max_photos'] as int,
  filters: ((j['filters'] as Json?) ?? const {}).map(
    (mode, fields) => MapEntry(
      PetMode.values.byName(mode),
      (fields as Json).map((k, v) => MapEntry(k, _strings(v))),
    ),
  ),
);
