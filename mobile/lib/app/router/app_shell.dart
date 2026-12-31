import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/accessibility/reduced_motion.dart';
import '../../features/messaging/presentation/inbox_cubit.dart';
import '../../features/messaging/presentation/messaging_widgets.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import 'app_routes.dart';

enum AppTab {
  discover(
    AppRoutes.discover,
    'Discover',
    Icons.explore_outlined,
    Icons.explore_rounded,
  ),
  matches(
    AppRoutes.matches,
    'Matches',
    Icons.join_inner_outlined,
    Icons.join_full_rounded,
  ),
  messages(
    AppRoutes.messages,
    'Messages',
    Icons.chat_bubble_outline_rounded,
    Icons.chat_bubble_rounded,
  ),
  myPets(AppRoutes.myPets, 'My Pets', Icons.pets_outlined, Icons.pets_rounded),
  profile(
    AppRoutes.profile,
    'Profile',
    Icons.person_outline_rounded,
    Icons.person_rounded,
  );

  const AppTab(this.path, this.label, this.icon, this.selectedIcon);

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final unread = context.select((InboxCubit c) => c.state.totalUnread);
    final narrow = MediaQuery.sizeOf(context).width < 360 || context.largeText;
    Widget icon(AppTab tab, IconData data) => tab == AppTab.messages
        ? UnreadBadge(unread, child: Icon(data))
        : Icon(data);
    return Scaffold(
      body: shell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            narrow ? AppSpacing.xs : AppSpacing.page,
            AppSpacing.xs,
            narrow ? AppSpacing.xs : AppSpacing.page,
            AppSpacing.smd,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(AppRadius.deck),
                  boxShadow: AppElevation.floating,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.deck),
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    removeBottom: true,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: narrow ? 2 : AppSpacing.sm,
                      ),
                      child: NavigationBar(
                        selectedIndex: shell.currentIndex,
                        animationDuration: context.motion(AppMotion.standard),
                        onDestinationSelected: (index) => shell.goBranch(
                          index,
                          initialLocation: index == shell.currentIndex,
                        ),
                        destinations: [
                          for (final tab in AppTab.values)
                            NavigationDestination(
                              icon: icon(tab, tab.icon),
                              selectedIcon: icon(tab, tab.selectedIcon),
                              label: tab.label,
                            ),
                        ],
                      ),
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
}
