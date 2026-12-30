import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/accessibility/reduced_motion.dart';
import '../../core/widgets/app_state_views.dart';
import '../theme/app_motion.dart';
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
    Icons.handshake_outlined,
    Icons.handshake_rounded,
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
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      position: DecorationPosition.foreground,
      child: NavigationBar(
        selectedIndex: shell.currentIndex,
        animationDuration: context.motion(AppMotion.standard),
        onDestinationSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        destinations: [
          for (final tab in AppTab.values)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    ),
  );
}

// TODO(features): replace each tab as its phase is built.
class UnavailableTabPage extends StatelessWidget {
  const UnavailableTabPage({super.key, required this.tab});

  final AppTab tab;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tab.label)),
    body: AppEmptyState(
      icon: tab.icon,
      title: '${tab.label} isn’t built yet',
      message: 'This preview is only available in development builds.',
      actionLabel: 'Back to welcome',
      onAction: () => context.go(AppRoutes.welcome),
    ),
  );
}
