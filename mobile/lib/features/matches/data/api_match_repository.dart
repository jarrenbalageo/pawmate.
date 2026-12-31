import '../../../core/errors/result.dart';
import '../../../core/network/api_client.dart';
import '../../discovery/data/api_discovery_repository.dart';
import '../../pets/domain/pet.dart';
import '../domain/pet_match.dart';

class ApiMatchRepository implements MatchRepository {
  ApiMatchRepository(this._api);
  final ApiClient _api;

  @override
  Future<Result<PetMatch?>> swipe(
    String petId,
    String targetId,
    PetMode mode,
    SwipeAction action,
  ) => _api.post(
    '/swipes',
    (j) => switch (j['match']) {
      final Json m => matchFromJson(m),
      _ => null,
    },
    body: {
      'pet_id': petId,
      'target_pet_id': targetId,
      'mode': mode.name,
      'action': action.name,
    },
  );

  @override
  Future<Result<MatchPage>> list(PetMode? mode, int page) => _api.getPage(
    '/matches?page=$page${mode == null ? '' : '&mode=${mode.name}'}',
    (j) => (
      matches: [
        for (final m in (j['data'] as List).cast<Json>()) matchFromJson(m),
      ],
      hasMore: (j['current_page'] as int) < (j['last_page'] as int),
    ),
  );

  @override
  Future<Result<PetMatch>> get(String id) =>
      _api.get('/matches/$id', matchFromJson);

  @override
  Future<Result<void>> unmatch(String id) =>
      _api.post('/matches/$id/unmatch', (_) {});
}

PetMatch matchFromJson(Json j) {
  final pet = j['pet'] as Json;
  return PetMatch(
    id: j['id'] as String,
    mode: PetMode.values.byName(j['mode'] as String),
    matchedAt: DateTime.parse(j['matched_at'] as String).toLocal(),
    petId: pet['id'] as String,
    petName: pet['name'] as String,
    candidate: candidateFromJson(j['candidate'] as Json),
  );
}
