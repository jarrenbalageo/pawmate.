import '../../../core/errors/result.dart';

enum SubjectType { pet, match, message }

/// What the viewer is looking at; the server resolves the owner behind it.
typedef SafetySubject = ({SubjectType type, String id});

enum ReportReason {
  animalAbuse('animal_abuse', 'Animal abuse or neglect'),
  harassment('harassment', 'Harassment or threats'),
  scam('scam', 'Scam or asking for money'),
  fakeProfile('fake_profile', 'Fake profile'),
  inappropriate('inappropriate', 'Inappropriate content'),
  spam('spam', 'Spam'),
  other('other', 'Something else');

  const ReportReason(this.key, this.label);
  final String key;
  final String label;
}

typedef ReportDraft = ({
  SafetySubject subject,
  ReportReason reason,
  String details,
  bool block,
});

typedef BlockedAccount = ({String id, String name, DateTime blockedAt});
typedef BlockPage = ({List<BlockedAccount> accounts, bool hasMore});

abstract interface class SafetyRepository {
  Future<Result<void>> report(ReportDraft draft);
  Future<Result<void>> block(SafetySubject subject);
  Future<Result<BlockPage>> blocks(int page);
  Future<Result<void>> unblock(String id);
}
