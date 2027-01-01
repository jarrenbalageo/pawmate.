import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/media/private_image.dart';
import '../../authentication/domain/entities/auth_user.dart';
import '../../matches/domain/pet_match.dart';
import '../../matches/presentation/matches_cubit.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/bloc/pets_cubit.dart';
import 'widgets/profile_tabs.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.user});

  final AuthUser user;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _loadedMatches = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedMatches && TickerMode.valuesOf(context).enabled) {
      final matchesCubit = context.read<MatchesCubit>();
      if (matchesCubit.state.matches == null) {
        _loadedMatches = true;
        matchesCubit.load();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.user.profile!;
    final pets = context.watch<PetsCubit>().state.pets ?? const <Pet>[];
    final matches =
        context.watch<MatchesCubit>().state.matches ?? const <PetMatch>[];
    final stats = [
      '${pets.length} ${pets.length == 1 ? 'pet' : 'pets'}',
      '${matches.length} ${matches.length == 1 ? 'match' : 'matches'}',
      if (profile.city.isNotEmpty) profile.city,
    ].join(' · ');

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: AppColors.background,
          title: Text(
            'Profile',
            style: AppTypography.h3.copyWith(fontWeight: FontWeight.w700),
          ),
          actions: [
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(
                Icons.settings_outlined,
                color: AppColors.primaryDark,
              ),
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: NestedScrollView(
              headerSliverBuilder: (context, _) => [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.sm,
                      AppSpacing.page,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.md,
                      children: [
                        Row(
                          spacing: AppSpacing.md,
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: AppColors.border,
                                shape: BoxShape.circle,
                              ),
                              child: ClipOval(
                                child: PrivateImage(
                                  path: profile.photoUrl,
                                  label: 'Your profile photo',
                                  fallback: Icons.person_outline_rounded,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 3,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      profile.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.h2.copyWith(
                                        color: AppColors.primaryDark,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    stats,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.mutedSmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Row(
                          spacing: AppSpacing.sm,
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.surface,
                                  foregroundColor: AppColors.textPrimary,
                                  side: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  minimumSize: const Size(0, 48),
                                ),
                                onPressed: () =>
                                    context.push(AppRoutes.editProfile),
                                child: const Text('Edit profile'),
                              ),
                            ),
                            _SquareAction(
                              tooltip: 'Add pet',
                              icon: Icons.add_rounded,
                              onPressed: () => context.push(AppRoutes.newPet),
                            ),
                            _SquareAction(
                              tooltip: 'Account settings',
                              icon: Icons.keyboard_arrow_down_rounded,
                              onPressed: () =>
                                  context.push(AppRoutes.settings),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _TabHeaderDelegate(
                    TabBar(
                      labelColor: AppColors.primaryDark,
                      unselectedLabelColor: AppColors.textSecondary,
                      indicatorColor: AppColors.primaryDark,
                      indicatorWeight: 2,
                      indicatorSize: TabBarIndicatorSize.label,
                      dividerColor: AppColors.hairline,
                      labelStyle: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      unselectedLabelStyle: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: const [
                        Tab(text: 'Pets'),
                        Tab(text: 'Matches'),
                        Tab(text: 'Plan'),
                      ],
                    ),
                  ),
                ),
              ],
              body: TabBarView(
                children: [
                  ProfilePetsTab(pets: pets),
                  ProfileMatchesTab(matches: matches),
                  const ProfilePlanTab(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SquareAction extends StatelessWidget {
  const _SquareAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 48,
    height: 48,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: EdgeInsets.zero,
        minimumSize: const Size(48, 48),
      ),
      onPressed: onPressed,
      child: Tooltip(message: tooltip, child: Icon(icon, size: 22)),
    ),
  );
}

class _TabHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _TabHeaderDelegate(this.tabBar);

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(color: AppColors.background, child: tabBar);

  @override
  bool shouldRebuild(_TabHeaderDelegate oldDelegate) => false;
}
