import 'dart:typed_data';

import '../../../core/errors/result.dart';
import '../../../core/network/api_client.dart';
import '../../authentication/data/auth_user_mapper.dart';
import '../../authentication/domain/entities/auth_user.dart';
import '../domain/owner_profile.dart';

class ApiOwnerProfileRepository implements OwnerProfileRepository {
  const ApiOwnerProfileRepository({required this._api, required this._publish});

  final ApiClient _api;
  final void Function(AuthUser user) _publish;

  @override
  Future<Result<void>> save(OwnerProfile profile) => _apply(
    _api.send(
      'PATCH',
      '/me',
      authUserFromJson,
      body: {
        'display_name': profile.displayName.trim(),
        'city_or_service_area': profile.city.trim(),
        'location_precision': profile.precision.name,
      },
    ),
  );

  @override
  Future<Result<void>> setPhoto(Uint8List bytes) =>
      _apply(_api.upload('/me/photo', bytes, authUserFromJson));

  @override
  Future<Result<void>> removePhoto() =>
      _apply(_api.send('DELETE', '/me/photo', authUserFromJson));

  Future<Result<void>> _apply(Future<Result<AuthUser>> call) async {
    final result = await call;
    if (result case Ok(:final value)) _publish(value);
    return result;
  }
}
