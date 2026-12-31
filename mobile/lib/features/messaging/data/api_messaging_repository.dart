import '../../../core/errors/result.dart';
import '../../../core/network/api_client.dart';
import '../../matches/data/api_match_repository.dart';
import '../domain/messaging.dart';

class ApiMessagingRepository implements MessagingRepository {
  ApiMessagingRepository(this._api);
  final ApiClient _api;

  String _path(String id) => '/conversations/$id';

  @override
  Future<Result<ConversationPage>> conversations(int page) => _api.getPage(
    '/conversations?page=$page',
    (j) => (
      conversations: [
        for (final c in (j['data'] as List).cast<Json>())
          Conversation(
            match: matchFromJson(c),
            lastMessage: switch (c['last_message']) {
              final Json m => _message(m),
              _ => null,
            },
          ),
      ],
      hasMore: (j['current_page'] as int) < (j['last_page'] as int),
    ),
  );

  @override
  Future<Result<MessagePage>> messages(String matchId, {String? before}) =>
      _api.getPage(
        '${_path(matchId)}/messages${before == null ? '' : '?before=$before'}',
        (j) => (
          messages: [
            for (final m in (j['data'] as List).cast<Json>()) _message(m),
          ],
          hasMore: j['has_more'] as bool,
        ),
      );

  @override
  Future<Result<ChatMessage>> send(
    String matchId,
    String body,
    String clientId,
  ) => _api.post(
    '${_path(matchId)}/messages',
    _message,
    body: {'body': body, 'client_id': clientId},
  );

  @override
  Future<Result<void>> markRead(String matchId) =>
      _api.post('${_path(matchId)}/read', (_) {});

  @override
  Future<Result<Activity>> activity() => _api.get(
    '/notifications',
    (j) => (
      alerts: [
        for (final a in (j['alerts'] as List).cast<Json>())
          if (alertTargetFrom(a) case final t?)
            ActivityAlert(
              id: a['id'] as String,
              target: t,
              title: a['title'] as String,
              body: a['body'] as String,
            ),
      ],
      unread: (j['unread'] as Json).cast<String, int>(),
    ),
  );

  @override
  Future<Result<void>> dismissAlerts(List<String> ids) =>
      _api.post('/notifications/read', (_) {}, body: {'ids': ids});

  @override
  Future<Result<void>> registerDevice(String token, String platform) =>
      _api.post(
        '/device-tokens',
        (_) {},
        body: {'token': token, 'platform': platform},
      );
}

ChatMessage _message(Json j) => ChatMessage(
  id: j['id'] as String,
  clientId: j['client_id'] as String?,
  body: j['body'] as String,
  mine: j['mine'] as bool,
  sentAt: DateTime.parse(j['sent_at'] as String).toLocal(),
  status: j['read'] == true ? MessageStatus.read : MessageStatus.sent,
);

AlertTarget? alertTargetFrom(Map<String, dynamic> data) {
  if (data['type'] == 'review_decided') {
    return switch ((data['pet_id'], data['record_id'])) {
      (final String pet, final String record) => (
        kind: AlertKind.reviewDecided,
        id: record,
        petId: pet,
      ),
      _ => null,
    };
  }
  final kind = switch (data['type']) {
    'new_match' => AlertKind.newMatch,
    'new_message' => AlertKind.newMessage,
    _ => null,
  };
  final id = data['match_id'];
  return kind == null || id is! String
      ? null
      : (kind: kind, id: id, petId: null);
}
