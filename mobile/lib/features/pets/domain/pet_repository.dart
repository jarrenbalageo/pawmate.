import 'dart:typed_data';

import '../../../core/errors/result.dart';
import 'pet.dart';
import 'pet_catalog.dart';

abstract interface class PetRepository {
  Future<Result<PetCatalog>> catalog();
  Future<Result<List<Pet>>> list();
  Future<Result<Pet>> get(String id);

  /// Creates the pet when it has no id, otherwise updates its fields.
  Future<Result<Pet>> save(Pet pet);
  Future<Result<Pet>> setStatus(String id, PetStatus status);
  Future<Result<void>> delete(String id);

  Future<Result<Pet>> addPhoto(String id, Uint8List bytes);
  Future<Result<Pet>> removePhoto(String id, String photoId);

  Future<Result<Pet>> setMode(
    String id,
    PetMode mode, {
    bool? active,
    bool? shareDetails,
    Map<String, Object?>? details,
  });
  Future<Result<Pet>> removeMode(String id, PetMode mode);

  Future<Result<Pet>> addHealthRecord(String id, HealthRecord record);
  Future<Result<Pet>> shareHealthRecord(String recordId, bool shared);
  Future<Result<Pet>> removeHealthRecord(String id, String recordId);
  Future<Result<Pet>> updateHealthRecord(HealthRecord record);
  Future<Result<Pet>> addRecordDocument(String recordId, Uint8List bytes);
  Future<Result<Pet>> removeRecordDocument(String recordId, String documentId);
  Future<Result<Pet>> requestVerification(String id, String recordId);
}
