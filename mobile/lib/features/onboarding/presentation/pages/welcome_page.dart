import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../widgets/welcome_illustration.dart';
import 'policy_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, this.showShellPreview = false});

  final bool showShellPreview;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.sm,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - AppSpacing.md).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [..._intro(context), _actions(context)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _intro(BuildContext context) => [
    ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Row(
        children: [
          const Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: BrandLogo(),
            ),
          ),
          if (showShellPreview)
            IconButton(
              tooltip: 'Preview main tabs (debug)',
              icon: const Icon(Icons.developer_mode_rounded),
              onPressed: () => context.go(AppRoutes.discover),
            ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.md),
    const Expanded(
      child: FadeSlideIn(
        child: SizedBox(height: 180, child: WelcomeIllustration()),
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    FadeSlideIn(
      offset: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: const Text(AppBrand.tagline, style: AppTypography.display),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Discover potential breeding partners, playmates, and companions '
            'for your pet, with clear health and profile information to '
            'guide each decision.',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    ),
  ];

  Widget _actions(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: 'Get started',
          onPressed: () => context.go(AppRoutes.register),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: 'I already have an account',
          variant: AppButtonVariant.secondary,
          onPressed: () => context.go(AppRoutes.login),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (final policy in Policy.welcomeLinks)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondaryStrong,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  textStyle: AppTypography.caption.copyWith(
                    decoration: TextDecoration.underline,
                  ),
                ),
                onPressed: () => context.push(AppRoutes.policy(policy.id)),
                child: Text(policy.linkLabel),
              ),
          ],
        ),
      ],
    ),
  );
}
