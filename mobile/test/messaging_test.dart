import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/features/messaging/data/api_messaging_repository.dart';
import 'package:pawmate/features/messaging/domain/messaging.dart';
import 'package:pawmate/features/messaging/presentation/chat_cubit.dart';
import 'package:pawmate/features/messaging/presentation/inbox_cubit.dart';
import 'package:pawmate/features/messaging/presentation/messaging_widgets.dart';
import 'package:pawmate/features/pets/domain/pet.dart';

import 'fake_auth_repository.dart';
import 'test_app.dart';

class FakePush implements PushService {
  final tokenEvents = StreamController<String>.broadcast();
  final openEvents = StreamController<AlertTarget>.broadcast();
  @override
  Future<void> start() async => tokenEvents.add('device');
  @override
  void stop() {}
  @override
  Stream<String> get tokens => tokenEvents.stream;
  @override
  Stream<void> get received => const Stream.empty();
  @override
  Stream<AlertTarget> get opened => openEvents.stream;
  @override
  String get platform => 'android';
}

const id = 'm-c1';

Future<void> open(
  WidgetTester tester,
  FakeMessagingRepository repo, {
  FakeMatchRepository? matches,
  PushService push = const NoPushService(),
  Size size = const Size(390, 844),
}) => pumpApp(
  tester,
  repo: FakeAuthRepository(user: testUser),
  matches: matches ?? FakeMatchRepository(matches: [testMatch()]),
  messaging: repo,
  push: push,
  size: size,
);

Future<void> send(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
  await tapOn(tester, find.byTooltip('Send'));
}

Future<void> tick(WidgetTester tester, Duration d) async {
  await tester.pump(d);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('chat, retry, receive, and unmatch', (tester) async {
    final repo = FakeMessagingRepository()..receive(id, 'Hi there');
    final matches = FakeMatchRepository(matches: [testMatch()]);
    await open(tester, repo, matches: matches);
    expect(find.byType(Badge), findsOneWidget);

    await tapOn(tester, find.text('Matches'));
    expect(find.byType(Badge), findsNWidgets(2));
    await tapOn(tester, find.text('Messages'));
    await tapOn(tester, find.text('Hi there'));
    expect(find.textContaining('Meet somewhere public'), findsOneWidget);

    repo.nextFailure = const NetworkFailure();
    await send(tester, 'Hello!');
    expect(find.text('Not sent'), findsOneWidget);
    await tapOn(tester, find.text('Retry'));
    expect(repo.sentIds.toSet(), hasLength(1));
    expect(RegExp(r'^[0-9a-f-]{36}$').hasMatch(repo.sentIds.first), isTrue);
    expect(find.textContaining('Sent'), findsOneWidget);

    final t = repo.thread(id);
    t[0] = t[0].copyWith(status: MessageStatus.read);
    repo.receive(id, 'Park on Sunday?');
    await tick(tester, ChatCubit.pollInterval);
    expect(find.text('Park on Sunday?'), findsOneWidget);
    expect(find.textContaining('Read'), findsOneWidget);

    await tapOn(tester, find.text('Luna'));
    await tapOn(tester, find.widgetWithText(FilledButton, 'Message'));
    expect(find.text('Park on Sunday?'), findsOneWidget);

    await goBack(tester);
    expect(find.byType(Badge), findsNothing);
    await tapOn(tester, find.text('Park on Sunday?'));
    await tapOn(tester, find.byTooltip('More options'));
    await tapOn(tester, find.text('Unmatch'));
    await tapOn(tester, find.widgetWithText(FilledButton, 'Unmatch'));
    expect(matches.matches, isEmpty);
    expect(find.text('No messages'), findsOneWidget);
  });

  testWidgets('older messages load and an ended match closes', (tester) async {
    final repo = FakeMessagingRepository()..pageSize = 2;
    for (final b in ['one', 'two', 'three']) {
      repo.receive(id, b);
    }
    final matches = FakeMatchRepository(matches: [testMatch()]);
    await open(tester, repo, matches: matches);
    await tapOn(tester, find.text('Messages'));
    await tapOn(tester, find.text('three'));
    expect(find.text('one'), findsNothing);
    await tapOn(tester, find.text('Show earlier messages'));
    await tick(tester, ChatCubit.pollInterval);
    expect(find.text('one'), findsOneWidget);

    matches.matches.clear();
    await tick(tester, ChatCubit.pollInterval);
    expect(find.text('Conversation unavailable'), findsOneWidget);
  });

  testWidgets('alerts and push taps open the right screen', (tester) async {
    final repo = FakeMessagingRepository();
    final push = FakePush();
    await open(tester, repo, push: push);
    expect(repo.devices, ['device']);

    repo
      ..receive(id, 'Ping')
      ..alerts.add(
        const ActivityAlert(
          id: 'a1',
          target: (kind: AlertKind.newMessage, id: id, petId: null),
          title: 'New message',
          body: 'Luna’s owner sent you a message.',
        ),
      );
    await tick(tester, InboxCubit.pollInterval);
    expect(repo.alerts, isEmpty);
    await tapOn(tester, find.text('New message'));
    expect(find.text('Ping'), findsOneWidget);
    await goBack(tester);

    push.openEvents.add((kind: AlertKind.newMatch, id: id, petId: null));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Message'), findsOneWidget);
  });

  testWidgets('review alerts refresh and open the record', (tester) async {
    const target = (kind: AlertKind.reviewDecided, id: 'r1', petId: 'p1');
    expect(
      alertTargetFrom({
        'type': 'review_decided',
        'pet_id': 'p1',
        'record_id': 'r1',
      }),
      target,
    );
    expect(alertTargetFrom({'type': 'review_decided'}), isNull);

    const record = HealthRecord(
      id: 'r1',
      type: 'vaccination',
      name: 'Rabies',
      source: 'document_uploaded',
      verification: 'submitted',
      documents: [(id: 'd1', url: '/d1')],
    );
    final pets = FakePetRepository([
      completePet.copyWith(healthRecords: [record]),
    ]);
    final repo = FakeMessagingRepository();
    final push = FakePush();
    await pumpApp(
      tester,
      repo: FakeAuthRepository(user: testUser),
      pets: pets,
      messaging: repo,
      push: push,
    );

    push.openEvents.add(target);
    await tester.pumpAndSettle();
    expect(find.text('Verification pending'), findsOneWidget);

    pets.pets['p1'] = completePet.copyWith(
      healthRecords: [record.copyWith(verification: 'rejected')],
    );
    void alert(String id) => repo.alerts.add(
      ActivityAlert(
        id: id,
        target: target,
        title: 'Review update',
        body: 'Open the app to see the result.',
      ),
    );
    alert('a1');
    await tick(tester, InboxCubit.pollInterval);
    expect(find.text('Verification pending'), findsNothing);

    await tapOn(tester, find.bySemanticsLabel('Dismiss'));
    await goBack(tester);
    expect(find.text('Rabies'), findsNothing);
    alert('a2');
    await tick(tester, InboxCubit.pollInterval);
    await tapOn(tester, find.text('Review update'));
    expect(find.text('Review update'), findsNothing);
    expect(find.text('Rabies'), findsWidgets);
  });

  testWidgets('Say hello opens the chat', (tester) async {
    await pumpApp(
      tester,
      repo: FakeAuthRepository(user: testUser),
      pets: FakePetRepository([completePet.copyWith(hasLocation: true)]),
      discovery: FakeDiscoveryRepository({
        PetMode.playdate: [testCandidate],
      }),
      matches: FakeMatchRepository(likedBy: {'c1'}),
    );
    await tapOn(tester, find.text('Like'));
    await tapOn(tester, find.text('Say hello'));
    expect(find.byTooltip('Send'), findsOneWidget);
  });

  testWidgets('messaging fits a small phone at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final repo = FakeMessagingRepository()..receive(id, 'Hi there');
    await open(tester, repo, size: const Size(320, 568));
    await tapOn(tester, find.text('Messages'));
    await tapOn(tester, find.byType(PetAvatar));
    repo.nextFailure = const NetworkFailure();
    await send(tester, 'Hello!');
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
