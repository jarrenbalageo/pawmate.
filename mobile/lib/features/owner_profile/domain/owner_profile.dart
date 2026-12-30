import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/result.dart';

part 'owner_profile.freezed.dart';

enum LocationPrecision { city, approximate }

@freezed
abstract class OwnerProfile with _$OwnerProfile {
  const factory OwnerProfile({
    required String displayName,
    required String city,
    @Default(LocationPrecision.city) LocationPrecision precision,
    @Default('not_submitted') String identityStatus,
    String? photoUrl,
  }) = _OwnerProfile;
}

abstract interface class OwnerProfileRepository {
  Future<Result<void>> save(OwnerProfile profile);
  Future<Result<void>> setPhoto(Uint8List bytes);
  Future<Result<void>> removePhoto();
}
