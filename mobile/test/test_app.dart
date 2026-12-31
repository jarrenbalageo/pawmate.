import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app/app.dart';
import 'package:pawmate/app/di.dart';
import 'package:pawmate/core/config/app_config.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/core/errors/result.dart';
import 'package:pawmate/core/media/photo_picker.dart';
import 'package:pawmate/features/authentication/domain/repositories/auth_repository.dart';
import 'package:pawmate/features/discovery/domain/discovery.dart';
import 'package:pawmate/features/matches/domain/pet_match.dart';
import 'package:pawmate/features/messaging/domain/messaging.dart';
import 'package:pawmate/features/owner_profile/domain/owner_profile.dart';
import 'package:pawmate/features/pets/domain/pet.dart';
import 'package:pawmate/features/pets/domain/pet_catalog.dart';
import 'package:pawmate/features/pets/domain/pet_repository.dart';

import 'package:pawmate/features/safety/domain/safety.dart';

import 'fake_auth_repository.dart';

class FakePicker implements PhotoPicker {
  @override
  Future<Result<Uint8List?>> pick() async => Ok(Uint8List(4));
}

class FakeProfileRepository implements OwnerProfileRepository {
  FakeProfileRepository(this.auth);
  final FakeAuthRepository auth;

  @override
  Future<Result<void>> save(OwnerProfile profile) =>
      auth.update(auth.user!.copyWith(profile: profile));

  @override
  Future<Result<void>> setPhoto(Uint8List bytes) =>
      save(auth.user!.profile!.copyWith(photoUrl: '/me/photo'));

  @override
  Future<Result<void>> removePhoto() =>
      save(auth.user!.profile!.copyWith(photoUrl: null));
}

const testCatalog = PetCatalog(
  species: [
    (id: 1, name: 'Dog', breeds: [(id: 10, name: 'Aspin')]),
    (id: 2, name: 'Cat', breeds: [(id: 20, name: 'Puspin')]),
  ],
  options: {
    'sex': ['male', 'female', 'unknown'],
    'age_confidence': ['exact', 'estimated', 'unknown'],
    'size_category': ['small', 'medium'],
    'activity_level': ['low', 'high'],
    'temperament_tags': ['calm', 'playful'],
    'record_type': ['vaccination', 'other'],
  },
  details: {
    PetMode.breeding: [
      ChoiceField('reproductive_status', ['intact', 'spayed_neutered']),
      TextFieldSpec('family_history'),
    ],
    PetMode.playdate: [
      ChoiceField('availability', ['weekends'], multiple: true),
      NumberField('meeting_radius_km'),
    ],
    PetMode.companion: [],
  },
  maxPhotos: 6,
  filters: {
    PetMode.playdate: {
      'availability': ['weekends'],
    },
  },
);

const completePet = Pet(
  id: 'p1',
  name: 'Bantay',
  speciesId: 1,
  speciesName: 'Dog',
  breedId: 10,
  breedName: 'Aspin',
  sex: 'male',
  ageConfidence: 'unknown',
  size: 'medium',
  city: 'Cebu City',
  temperament: ['calm'],
  activity: 'low',
  bio: 'Friendly.',
  status: PetStatus.active,
  completeness: 100,
  photos: [
    PetPhoto(
      id: 'f1',
      url: '/f1',
      thumbnailUrl: '/f1',
      moderationStatus: 'pending',
    ),
  ],
  modes: [
    PetModeSettings(mode: PetMode.playdate, isActive: true),
    PetModeSettings(mode: PetMode.companion, isActive: true),
  ],
);

class FakePetRepository implements PetRepository {
  FakePetRepository([List<Pet> pets = const []]) {
    for (final p in pets) {
      this.pets[p.id] = p;
    }
  }

  final pets = <String, Pet>{};
  Failure? nextFailure;
  var _seq = 0;

  Future<Result<T>> _run<T>(T Function() body) async {
    final failure = nextFailure;
    nextFailure = null;
    return failure == null ? Ok(body()) : Err(failure);
  }

  Future<Result<Pet>> _put(Pet pet) => _run(() {
    final missing = [
      if (pet.photos.isEmpty) 'photos',
      if (pet.speciesId == null) 'species',
      if (pet.sex == null) 'sex',
      if (pet.ageConfidence == null) 'age',
      if (pet.size == null) 'size_category',
      if (pet.modes.isEmpty) 'modes',
    ];
    return pets[pet.id] = pet.copyWith(
      missingFields: missing,
      completeness: 100 - missing.length * 15,
    );
  });

  Future<Result<Pet>> _change(String id, Pet Function(Pet) f) =>
      _put(f(pets[id]!));

  @override
  Future<Result<PetCatalog>> catalog() => _run(() => testCatalog);
  @override
  Future<Result<List<Pet>>> list() => _run(() => pets.values.toList());
  @override
  Future<Result<Pet>> get(String id) => _run(() => pets[id]!);
  @override
  Future<Result<Pet>> save(Pet pet) =>
      _put(pet.isNew ? pet.copyWith(id: 'new${_seq++}') : pet);
  @override
  Future<Result<Pet>> setStatus(String id, PetStatus status) =>
      _change(id, (p) => p.copyWith(status: status));
  @override
  Future<Result<void>> delete(String id) => _run(() => pets.remove(id));
  @override
  Future<Result<Pet>> addPhoto(String id, Uint8List bytes) => _change(
    id,
    (p) => p.copyWith(
      photos: [
        ...p.photos,
        completePet.photos.first.copyWith(id: '${_seq++}'),
      ],
    ),
  );
  @override
  Future<Result<Pet>> removePhoto(String id, String photoId) => _change(
    id,
    (p) => p.copyWith(photos: p.photos.where((f) => f.id != photoId).toList()),
  );
  @override
  Future<Result<Pet>> setMode(
    String id,
    PetMode mode, {
    bool? active,
    bool? shareDetails,
    Map<String, Object?>? details,
  }) => _change(id, (p) {
    final old =
        p.modeSettings(mode) ?? PetModeSettings(mode: mode, isActive: true);
    final next = old.copyWith(
      isActive: active ?? old.isActive,
      shareDetails: shareDetails ?? old.shareDetails,
      details: details ?? old.details,
    );
    return p.copyWith(
      modes: [...p.modes.where((m) => m.mode != mode), next]
        ..sort((a, b) => a.mode.index - b.mode.index),
    );
  });
  @override
  Future<Result<Pet>> removeMode(String id, PetMode mode) => _change(
    id,
    (p) => p.copyWith(modes: p.modes.where((m) => m.mode != mode).toList()),
  );
  @override
  Future<Result<Pet>> addHealthRecord(String id, HealthRecord record) =>
      _change(
        id,
        (p) => p.copyWith(
          healthRecords: [
            ...p.healthRecords,
            record.copyWith(id: '${_seq++}'),
          ],
        ),
      );
  @override
  Future<Result<Pet>> shareHealthRecord(String recordId, bool shared) =>
      _change(
        pets.values
            .firstWhere((p) => p.healthRecords.any((r) => r.id == recordId))
            .id,
        (p) => p.copyWith(
          healthRecords: [
            for (final r in p.healthRecords)
              r.id == recordId ? r.copyWith(shared: shared) : r,
          ],
        ),
      );
  Future<Result<Pet>> _record(
    String recordId,
    HealthRecord Function(HealthRecord) f,
  ) => _change(
    pets.values
        .firstWhere((p) => p.healthRecords.any((r) => r.id == recordId))
        .id,
    (p) => p.copyWith(
      healthRecords: [
        for (final r in p.healthRecords) r.id == recordId ? f(r) : r,
      ],
    ),
  );

  HealthRecord _reset(HealthRecord r) => r.copyWith(
    verification: 'not_submitted',
    review: null,
    source: r.documents.isEmpty ? 'owner_provided' : 'document_uploaded',
  );

  @override
  Future<Result<Pet>> updateHealthRecord(HealthRecord record) => _record(
    record.id,
    (r) => _reset(r.copyWith(type: record.type, name: record.name)),
  );
  @override
  Future<Result<Pet>> addRecordDocument(String recordId, Uint8List bytes) =>
      _record(
        recordId,
        (r) => _reset(
          r.copyWith(
            documents: [...r.documents, (id: 'd${_seq++}', url: '/d')],
          ),
        ),
      );
  @override
  Future<Result<Pet>> removeRecordDocument(String recordId, String docId) =>
      _record(
        recordId,
        (r) => _reset(
          r.copyWith(
            documents: r.documents.where((d) => d.id != docId).toList(),
          ),
        ),
      );
  @override
  Future<Result<Pet>> requestVerification(String id, String recordId) =>
      _record(recordId, (r) => r.copyWith(verification: 'submitted'));

  @override
  Future<Result<Pet>> removeHealthRecord(String id, String recordId) => _change(
    id,
    (p) => p.copyWith(
      healthRecords: p.healthRecords.where((r) => r.id != recordId).toList(),
    ),
  );
}

Future<FakeAuthRepository> pumpApp(
  WidgetTester tester, {
  FakeAuthRepository? repo,
  FakePetRepository? pets,
  FakeDiscoveryRepository? discovery,
  FakeMatchRepository? matches,
  FakeMessagingRepository? messaging,
  FakeSafetyRepository? safety,
  PushService push = const NoPushService(),
  bool onMyPets = false,
  Size size = const Size(390, 844),
  Key? boundary,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = repo ?? FakeAuthRepository();
  final di = configureDependencies(
    const AppConfig(environment: AppEnvironment.development, apiBaseUrl: ''),
    container: GetIt.asNewInstance(),
  );
  Future<void> swap<T extends Object>(T value) async {
    await di.unregister<T>();
    di.registerSingleton<T>(value);
  }

  await swap<AuthRepository>(auth);
  await swap<OwnerProfileRepository>(FakeProfileRepository(auth));
  await swap<PetRepository>(pets ?? FakePetRepository());
  await swap<PhotoPicker>(FakePicker());
  await swap<DiscoveryRepository>(discovery ?? FakeDiscoveryRepository());
  await swap<LocationSource>(FakeLocationSource());
  final matchRepo = matches ?? FakeMatchRepository();
  await swap<MatchRepository>(matchRepo);
  await swap<MessagingRepository>(
    (messaging ?? FakeMessagingRepository())..matchRepo = matchRepo,
  );
  await swap<PushService>(push);
  await swap<SafetyRepository>(safety ?? FakeSafetyRepository());
  addTearDown(di.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: App(key: UniqueKey(), di: di),
    ),
  );
  await tester.pumpAndSettle();
  if (onMyPets) await tapOn(tester, find.text('My Pets'));
  return auth;
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> enterAll(WidgetTester tester, List<String> values) async {
  for (final (i, value) in values.indexed) {
    await tester.enterText(find.byType(TextFormField).at(i), value);
  }
  await tester.pump();
}

Future<void> goBack(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

const testCandidate = Candidate(
  id: 'c1',
  name: 'Luna',
  species: 'Dog',
  breed: 'Beagle',
  sex: 'female',
  ageMonths: 30,
  size: 'medium',
  city: 'Cebu City',
  distanceKm: 5,
  temperament: ['calm'],
  activity: 'low',
  bio: 'Loves the park.',
  details: {
    'availability': ['weekends'],
  },
  healthRecords: [HealthRecord(id: 'r1', type: 'vaccination', name: 'Rabies')],
  ownerName: 'Alex',
  fit: FitStatus.profileFit,
  factors: [
    (
      label: 'Availability',
      detail: 'Shared availability: weekends.',
      outcome: FactorOutcome.match,
    ),
  ],
  disclaimer: 'Supervise play.',
);

class FakeLocationSource implements LocationSource {
  @override
  Future<Result<Coordinates>> current() async =>
      const Ok((latitude: 10.3, longitude: 123.9));
}

class FakeDiscoveryRepository implements DiscoveryRepository {
  FakeDiscoveryRepository([this.results = const {}]);

  final Map<PetMode, List<Candidate>> results;
  final filters = <PetMode, DiscoveryFilters>{};
  Failure? nextFailure;
  Coordinates? located;

  @override
  Future<Result<DiscoveryPage>> search(
    String petId,
    PetMode mode,
    int page,
  ) async {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) return Err(failure);
    final f = filters[mode] ?? const DiscoveryFilters();
    return Ok((
      candidates: f.activeCount > 0 ? const [] : results[mode] ?? const [],
      hasMore: false,
      filters: f,
      defaultDistanceKm: 50,
    ));
  }

  @override
  Future<Result<void>> saveFilters(
    String petId,
    PetMode mode,
    DiscoveryFilters f,
  ) async {
    filters[mode] = f;
    return const Ok(null);
  }

  @override
  Future<Result<Pet>> saveLocation(String petId, Coordinates at) async {
    located = at;
    return Ok(completePet.copyWith(hasLocation: true));
  }
}

PetMatch testMatch([Candidate c = testCandidate]) => PetMatch(
  id: 'm-${c.id}',
  mode: PetMode.playdate,
  matchedAt: DateTime(2026, 12, 30),
  petId: 'p1',
  petName: 'Bantay',
  candidate: c,
);

class FakeMatchRepository implements MatchRepository {
  FakeMatchRepository({this.likedBy = const {}, List<PetMatch>? matches})
    : matches = [...?matches];

  final Set<String> likedBy;
  final List<PetMatch> matches;
  final swipes = <String, SwipeAction>{};
  Failure? nextFailure;

  @override
  Future<Result<PetMatch?>> swipe(
    String petId,
    String targetId,
    PetMode mode,
    SwipeAction action,
  ) async {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) return Err(failure);
    swipes[targetId] = action;
    if (action == SwipeAction.pass || !likedBy.contains(targetId)) {
      return const Ok(null);
    }
    final m = testMatch();
    matches.add(m);
    return Ok(m);
  }

  @override
  Future<Result<MatchPage>> list(PetMode? mode, int page) async => Ok((
    matches: matches.where((m) => mode == null || m.mode == mode).toList(),
    hasMore: false,
  ));

  @override
  Future<Result<PetMatch>> get(String id) async =>
      Ok(matches.firstWhere((m) => m.id == id));

  @override
  Future<Result<void>> unmatch(String id) async {
    matches.removeWhere((m) => m.id == id);
    return const Ok(null);
  }
}

class FakeMessagingRepository implements MessagingRepository {
  late FakeMatchRepository matchRepo;
  final threads = <String, List<ChatMessage>>{}; // Newest first.
  final alerts = <ActivityAlert>[];
  final devices = <String>[];
  final sentIds = <String>[];
  Failure? nextFailure;
  var pageSize = 30;

  List<ChatMessage> thread(String id) => threads.putIfAbsent(id, () => []);

  void receive(String id, String body) {
    final t = thread(id);
    t.insert(
      0,
      ChatMessage(
        id: 'in${t.length}',
        body: body,
        mine: false,
        sentAt: DateTime.now(),
      ),
    );
  }

  bool _gone(String id) => !matchRepo.matches.any((m) => m.id == id);
  static const _notFound = ValidationFailure('Gone', code: 'not_found');

  @override
  Future<Result<ConversationPage>> conversations(int page) async => Ok((
    conversations: [
      for (final m in matchRepo.matches)
        Conversation(match: m, lastMessage: thread(m.id).firstOrNull),
    ],
    hasMore: false,
  ));

  @override
  Future<Result<MessagePage>> messages(String matchId, {String? before}) async {
    if (_gone(matchId)) return const Err(_notFound);
    final t = thread(matchId);
    final start = before == null ? 0 : t.indexWhere((m) => m.id == before) + 1;
    return Ok((
      messages: t.skip(start).take(pageSize).toList(),
      hasMore: t.length > start + pageSize,
    ));
  }

  @override
  Future<Result<ChatMessage>> send(
    String matchId,
    String body,
    String clientId,
  ) async {
    sentIds.add(clientId);
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) return Err(failure);
    final m = ChatMessage(
      id: 'out${sentIds.length}',
      clientId: clientId,
      body: body,
      mine: true,
      sentAt: DateTime.now(),
    );
    thread(matchId).insert(0, m);
    return Ok(m);
  }

  @override
  Future<Result<void>> markRead(String matchId) async {
    threads[matchId] = [
      for (final m in thread(matchId))
        m.mine ? m : m.copyWith(status: MessageStatus.read),
    ];
    return const Ok(null);
  }

  @override
  Future<Result<Activity>> activity() async => Ok((
    alerts: [...alerts],
    unread: {
      for (final e in threads.entries)
        if (e.value.where((m) => !m.mine && m.status != MessageStatus.read)
            case final unread when unread.isNotEmpty)
          e.key: unread.length,
    },
  ));

  @override
  Future<Result<void>> dismissAlerts(List<String> ids) async {
    alerts.removeWhere((a) => ids.contains(a.id));
    return const Ok(null);
  }

  @override
  Future<Result<void>> registerDevice(String token, String platform) async {
    devices.add(token);
    return const Ok(null);
  }
}

class FakeSafetyRepository implements SafetyRepository {
  final reports = <ReportDraft>[];
  final blocked = <SafetySubject>[];
  final accounts = <BlockedAccount>[];
  Failure? nextFailure;

  /// Mirrors the server hiding the blocked owner.
  VoidCallback? onBlock;

  Future<Result<T>> _run<T>(T Function() body) async {
    final failure = nextFailure;
    nextFailure = null;
    return failure == null ? Ok(body()) : Err(failure);
  }

  void _block(SafetySubject s) {
    blocked.add(s);
    accounts.add((id: s.id, name: 'Ana', blockedAt: DateTime(2026, 12)));
    onBlock?.call();
  }

  @override
  Future<Result<void>> report(ReportDraft draft) => _run(() {
    reports.add(draft);
    if (draft.block) _block(draft.subject);
  });
  @override
  Future<Result<void>> block(SafetySubject subject) =>
      _run(() => _block(subject));
  @override
  Future<Result<BlockPage>> blocks(int page) =>
      _run(() => (accounts: [...accounts], hasMore: false));
  @override
  Future<Result<void>> unblock(String id) =>
      _run(() => accounts.removeWhere((a) => a.id == id));
}
