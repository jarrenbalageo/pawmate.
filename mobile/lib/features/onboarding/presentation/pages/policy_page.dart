import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_status.dart';
import '../../../../core/widgets/app_surfaces.dart';

// TODO(legal): replace these drafts with counsel-reviewed policies.
enum Policy {
  privacy('privacy', 'Privacy', 'Privacy notice', [
    (
      'Approximate location',
      'Other owners see a general area or approximate distance. Your exact '
          'home location stays private.',
    ),
    (
      'Private health documents',
      'Uploaded health documents are private by default. Only you and '
          'authorized reviewers can open them.',
    ),
    (
      'Your consent',
      'We ask for your consent before processing personal data and your '
          'pet’s health records.',
    ),
    (
      'Control over your data',
      'You’ll be able to access, correct, and delete your account data.',
    ),
  ]),
  terms('terms', 'Terms', 'Terms of use', [
    (
      'Your account',
      'Keep your login details private and give accurate information about '
          'yourself and your pets.',
    ),
    (
      'No animal sales',
      'Selling animals, auctions, and unmoderated commercial breeding aren’t '
          'allowed.',
    ),
    (
      'Your decisions',
      'You’re responsible for decisions about your pets and for following '
          'local laws.',
    ),
  ]),
  community('community_rules', 'Community rules', 'Community rules', [
    (
      'Honest profiles',
      'Share accurate information and only claim verification that has been '
          'completed.',
    ),
    (
      'Respect other owners',
      'Harassment, spam, and pressure to breed or meet aren’t allowed.',
    ),
    (
      'Stay safe',
      'You can report, block, or unmatch anyone. Moderators review reports '
          'and may restrict accounts.',
    ),
  ]),
  welfare('animal_welfare', 'Animal welfare', 'Animal welfare principles', [
    (
      'Welfare comes first',
      'Safety and eligibility checks run before any profile is ranked.',
    ),
    (
      'Talk to a veterinarian',
      'A match is an introduction. Consult a qualified veterinarian and '
          'follow local laws before any breeding decision.',
    ),
    (
      'No guarantees',
      'We don’t provide veterinary advice, genetic counselling, fertility '
          'assessment, or any guarantee of healthy offspring.',
    ),
    (
      'Supervised introductions',
      'Arrange a supervised introduction and watch how both animals respond.',
    ),
    (
      'Report concerns',
      'Report suspected animal abuse so it can be escalated promptly.',
    ),
  ]);

  const Policy(this.id, this.linkLabel, this.title, this.sections);

  final String id;
  final String linkLabel;
  final String title;
  final List<(String, String)> sections;

  static const welcomeLinks = [privacy, terms, welfare];

  static Policy? fromId(String? id) =>
      values.where((policy) => policy.id == id).firstOrNull;
}

class PolicyPage extends StatelessWidget {
  const PolicyPage({super.key, required this.policy});

  final Policy policy;

  @override
  Widget build(BuildContext context) => AppPage(
    title: policy.title,
    children: [
      const AppBanner(
        tone: AppTone.warning,
        message: 'Draft summary. The final policy is still under review.',
      ),
      for (final (heading, body) in policy.sections) ...[
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(heading, style: AppTypography.h3),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                body,
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}
