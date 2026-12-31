import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app/theme/app_colors.dart';
import 'package:pawmate/app/theme/app_spacing.dart';
import 'package:pawmate/app/theme/app_theme.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/core/widgets/app_button.dart';
import 'package:pawmate/core/widgets/app_state_views.dart';
import 'package:pawmate/core/widgets/app_status.dart';
import 'package:pawmate/core/widgets/app_surfaces.dart';
import 'package:pawmate/core/widgets/fade_slide_in.dart';
import 'package:pawmate/features/onboarding/presentation/widgets/welcome_illustration.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

Widget _host(Widget child, {MediaQueryData media = const MediaQueryData()}) =>
    MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: media,
        child: Scaffold(body: child),
      ),
    );

void main() {
  test('text and control colors meet contrast targets', () {
    final textPairs = [
      for (final tone in AppTone.values) (tone.foreground, tone.background),
      (AppColors.surface, AppColors.primary),
      (AppColors.onAccent, AppColors.accent),
      (AppColors.textSecondary, AppColors.background),
      (AppColors.textSecondary, AppColors.surface),
      (AppColors.primary, AppColors.background),
      (AppColors.danger, AppColors.background),
      for (final s in [ModeStyle.calm, ModeStyle.lively, ModeStyle.warm]) ...[
        (s.ink, s.surface),
        (s.ink, s.tint),
        (s.onSolid, s.solid),
        (s.onLike, s.like),
        (AppColors.textSecondaryStrong, s.surface),
      ],
      (AppColors.primaryTint, AppColors.primaryDark),
      (AppColors.surface, AppColors.textPrimary),
    ];
    for (final (fg, bg) in textPairs) {
      expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: '$fg/$bg');
    }
    expect(
      _contrast(AppColors.controlBorder, AppColors.background),
      greaterThanOrEqualTo(3),
    );
  });

  for (final media in const [
    MediaQueryData(disableAnimations: true),
    MediaQueryData(reduceMotion: true),
  ]) {
    testWidgets('reduced motion stops loops and movement '
        '(${media.reduceMotion ? 'iOS' : 'Android'})', (tester) async {
      await tester.pumpWidget(
        _host(
          const Column(
            children: [
              AppSkeleton(),
              SizedBox(height: 200, child: WelcomeIllustration()),
              FadeSlideIn(child: Text('Hello')),
            ],
          ),
          media: media,
        ),
      );
      final transform = tester.widget<Transform>(
        find.descendant(
          of: find.byType(FadeSlideIn),
          matching: find.byType(Transform),
        ),
      );
      expect(transform.transform.getTranslation().y, 0);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('loading button ignores taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(AppButton(label: 'Save', isLoading: true, onPressed: () => taps++)),
    );
    await tester.tap(find.byType(AppButton));
    expect(taps, 0);
  });

  testWidgets('network failures show the offline state', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      _host(
        AppErrorState(
          failure: const NetworkFailure(),
          onRetry: () => retries++,
        ),
      ),
    );
    expect(find.text('You’re offline'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retries, 1);
  });

  testWidgets('dialog and sheet open and resolve', (tester) async {
    bool? confirmed;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => Column(
            children: [
              TextButton(
                onPressed: () async => confirmed = await showAppConfirmDialog(
                  context,
                  title: 'Remove?',
                  message: 'Sure?',
                  confirmLabel: 'Remove',
                  destructive: true,
                ),
                child: const Text('dialog'),
              ),
              TextButton(
                onPressed: () => showAppSheet<void>(
                  context,
                  title: 'Filters',
                  child: const Text('Body'),
                ),
                child: const Text('sheet'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);

    await tester.tap(find.text('sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
  });
}
