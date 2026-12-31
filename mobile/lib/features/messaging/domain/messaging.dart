import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/result.dart';
import '../../matches/domain/pet_match.dart';

part 'messaging.freezed.dart';

const maxMessageLength = 2000;

enum MessageStatus { sending, failed, sent, read }

@freezed
abstract class ChatMessage with _$ChatMessage {
  const ChatMessage._();
  const factory ChatMessage({
    required String id,
    String? clientId,
    required String body,
    required bool mine,
    required DateTime sentAt,
    @Default(MessageStatus.sent) MessageStatus status,
  }) = _ChatMessage;

  /// Not yet confirmed by the server.
  bool get pending =>
      status == MessageStatus.sending || status == MessageStatus.failed;
}

@freezed
abstract class Conversation with _$Conversation {
  const factory Conversation({
    required PetMatch match,
    ChatMessage? lastMessage,
  }) = _Conversation;
}

enum AlertKind { newMatch, newMessage }

typedef AlertTarget = ({AlertKind kind, String matchId});

@freezed
abstract class ActivityAlert with _$ActivityAlert {
  const ActivityAlert._();
  const factory ActivityAlert({
    required String id,
    required AlertKind kind,
    required String matchId,
    required String title,
    required String body,
  }) = _ActivityAlert;

  AlertTarget get target => (kind: kind, matchId: matchId);
}

typedef ConversationPage = ({List<Conversation> conversations, bool hasMore});

/// Newest first.
typedef MessagePage = ({List<ChatMessage> messages, bool hasMore});
typedef Activity = ({List<ActivityAlert> alerts, Map<String, int> unread});

abstract interface class MessagingRepository {
  Future<Result<ConversationPage>> conversations(int page);
  Future<Result<MessagePage>> messages(String matchId, {String? before});

  /// Retrying with the same [clientId] never duplicates the message.
  Future<Result<ChatMessage>> send(
    String matchId,
    String body,
    String clientId,
  );
  Future<Result<void>> markRead(String matchId);
  Future<Result<Activity>> activity();
  Future<Result<void>> dismissAlerts(List<String> ids);
  Future<Result<void>> registerDevice(String token, String platform);
}

abstract interface class PushService {
  /// Asks for permission and starts delivering events. Safe to call repeatedly.
  Future<void> start();

  /// Stops delivering events. The server drops the device on logout.
  void stop();

  Stream<String> get tokens;
  Stream<void> get received;
  Stream<AlertTarget> get opened;
  String get platform;
}

class NoPushService implements PushService {
  const NoPushService();
  @override
  Future<void> start() async {}
  @override
  void stop() {}
  @override
  Stream<String> get tokens => const Stream.empty();
  @override
  Stream<void> get received => const Stream.empty();
  @override
  Stream<AlertTarget> get opened => const Stream.empty();
  @override
  String get platform => 'android';
}
