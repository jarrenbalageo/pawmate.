import 'dart:typed_data';

import '../../../core/errors/result.dart';
import '../../../core/network/api_client.dart';
import '../domain/pet.dart';
import '../domain/pet_catalog.dart';
import '../domain/pet_repository.dart';
import 'pet_mapper.dart';

class ApiPetRepository implements PetRepository {
  ApiPetRepository(this._api);

  final ApiClient _api;
  PetCatalog? _catalog;

  @override
  Future<Result<PetCatalog>> catalog() async {
    if (_catalog case final cached?) return Ok(cached);
    final result = await _api.get('/pet-options', catalogFromJson);
    if (result case Ok(:final value) when value.species.isNotEmpty) {
      _catalog = value;
    }
    return result;
  }

  @override
  Future<Result<List<Pet>>> list() => _api.getList('/pets', petFromJson);

  @override
  Future<Result<Pet>> get(String id) => _api.get('/pets/$id', petFromJson);

  @override
  Future<Result<Pet>> save(Pet pet) => pet.isNew
      ? _api.post('/pets', petFromJson, body: petToJson(pet))
      : _api.send(
          'PATCH',
          '/pets/${pet.id}',
          petFromJson,
          body: petToJson(pet),
        );

  @override
  Future<Result<Pet>> setStatus(String id, PetStatus status) => _api.send(
    'PATCH',
    '/pets/$id',
    petFromJson,
    body: {'profile_status': status.name},
  );

  @override
  Future<Result<void>> delete(String id) =>
      _api.send('DELETE', '/pets/$id', (_) {});

  @override
  Future<Result<Pet>> addPhoto(String id, Uint8List bytes) =>
      _api.upload('/pets/$id/photos', bytes, petFromJson);

  @override
  Future<Result<Pet>> removePhoto(String id, String photoId) =>
      _api.send('DELETE', '/pets/$id/photos/$photoId', petFromJson);

  @override
  Future<Result<Pet>> setMode(
    String id,
    PetMode mode, {
    bool? active,
    bool? shareDetails,
    Map<String, Object?>? details,
  }) => _api.send(
    'PUT',
    '/pets/$id/modes/${mode.name}',
    petFromJson,
    body: {
      'is_active': ?active,
      'share_details': ?shareDetails,
      'details': ?details,
    },
  );

  @override
  Future<Result<Pet>> removeMode(String id, PetMode mode) =>
      _api.send('DELETE', '/pets/$id/modes/${mode.name}', petFromJson);

  @override
  Future<Result<Pet>> addHealthRecord(String id, HealthRecord record) =>
      _api.post(
        '/pets/$id/health-records',
        petFromJson,
        body: recordToJson(record),
      );

  @override
  Future<Result<Pet>> shareHealthRecord(String recordId, bool shared) =>
      _api.send(
        'PATCH',
        '/health-records/$recordId',
        petFromJson,
        body: {'share_summary': shared},
      );

  @override
  Future<Result<Pet>> removeHealthRecord(String id, String recordId) =>
      _api.send('DELETE', '/pets/$id/health-records/$recordId', petFromJson);

  @override
  Future<Result<Pet>> updateHealthRecord(HealthRecord record) => _api.send(
    'PATCH',
    '/health-records/${record.id}',
    petFromJson,
    body: recordToJson(record),
  );

  @override
  Future<Result<Pet>> addRecordDocument(String recordId, Uint8List bytes) =>
      _api.upload('/health-records/$recordId/documents', bytes, petFromJson);

  @override
  Future<Result<Pet>> removeRecordDocument(
    String recordId,
    String documentId,
  ) => _api.send(
    'DELETE',
    '/health-records/$recordId/documents/$documentId',
    petFromJson,
  );

  @override
  Future<Result<Pet>> requestVerification(String id, String recordId) =>
      _api.post(
        '/pets/$id/verification-requests',
        petFromJson,
        body: {'health_record_id': recordId},
      );
}
