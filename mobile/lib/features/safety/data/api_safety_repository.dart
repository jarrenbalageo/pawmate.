import '../../../core/errors/result.dart';
import '../../../core/network/api_client.dart';
import '../domain/safety.dart';

class ApiSafetyRepository implements SafetyRepository {
  ApiSafetyRepository(this._api);
  final ApiClient _api;

  static void _ignore(Json _) {}

  Json _subject(SafetySubject s) => {
    'subject_type': s.type.name,
    'subject_id': s.id,
  };

  @override
  Future<Result<void>> report(ReportDraft d) => _api.post(
    '/reports',
    _ignore,
    body: {
      ..._subject(d.subject),
      'reason': d.reason.key,
      'details': d.details.trim().isEmpty ? null : d.details.trim(),
      'block': d.block,
    },
  );

  @override
  Future<Result<void>> block(SafetySubject subject) =>
      _api.post('/blocks', _ignore, body: _subject(subject));

  @override
  Future<Result<BlockPage>> blocks(int page) => _api.getPage(
    '/blocks?page=$page',
    (j) => (
      accounts: [
        for (final b in (j['data'] as List).cast<Json>())
          (
            id: b['id'] as String,
            name: b['display_name'] as String? ?? 'Unknown owner',
            blockedAt: DateTime.parse(b['blocked_at'] as String).toLocal(),
          ),
      ],
      hasMore: (j['current_page'] as int) < (j['last_page'] as int),
    ),
  );

  @override
  Future<Result<void>> unblock(String id) =>
      _api.send('DELETE', '/blocks/$id', _ignore);
}
