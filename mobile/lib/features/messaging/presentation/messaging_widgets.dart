import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/media/private_image.dart';
import '../../discovery/domain/discovery.dart';
import '../domain/messaging.dart';
import 'inbox_cubit.dart';

class PetAvatar extends StatelessWidget {
  const PetAvatar(this.pet, {super.key, this.size = 56});
  final Candidate pet;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox.square(
      dimension: size,
      child: PrivateImage(
        path: pet.photos.firstOrNull?.thumbnailUrl,
        label: 'Photo of ${pet.name}',
        fallback: Icons.pets_outlined,
      ),
    ),
  );
}

class UnreadBadge extends StatelessWidget {
  const UnreadBadge(this.count, {super.key, this.child});
  final int count;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return child ?? const SizedBox.shrink();
    return Semantics(
      label: '$count unread',
      excludeSemantics: true,
      child: Badge(
        backgroundColor: AppColors.accent,
        textColor: AppColors.onAccent,
        largeSize: child == null ? 22 : null,
        padding: child == null
            ? const EdgeInsets.symmetric(horizontal: AppSpacing.sm)
            : null,
        label: Text(count > 99 ? '99+' : '$count'),
        child: child,
      ),
    );
  }
}

/// Time for today, otherwise the date.
String shortTime(BuildContext context, DateTime at) {
  final l = MaterialLocalizations.of(context);
  return DateUtils.isSameDay(at, DateTime.now())
      ? l.formatTimeOfDay(TimeOfDay.fromDateTime(at))
      : l.formatShortMonthDay(at);
}

String alertRoute(AlertTarget t) => switch (t.kind) {
  AlertKind.newMatch => AppRoutes.match(t.id),
  AlertKind.newMessage => AppRoutes.chat(t.id),
  AlertKind.reviewDecided => AppRoutes.record(t.petId!, t.id),
};

/// Overlays new activity and follows tapped push notifications.
class ActivityHost extends StatefulWidget {
  const ActivityHost({super.key, required this.onOpen, required this.child});
  final ValueChanged<AlertTarget> onOpen;
  final Widget child;

  @override
  State<ActivityHost> createState() => _ActivityHostState();
}

class _ActivityHostState extends State<ActivityHost> {
  late final _cubit = context.read<InboxCubit>();
  late final AppLifecycleListener _lifecycle;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: _cubit.resume,
      onHide: _cubit.pause,
    );
  }

  @override
  void dispose() {
    _hide?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<InboxCubit, InboxState>(
        listenWhen: (a, b) => b.opened != null && a.opened != b.opened,
        listener: (_, s) {
          _cubit.clearOpened();
          widget.onOpen(s.opened!);
        },
      ),
      BlocListener<InboxCubit, InboxState>(
        listenWhen: (a, b) => a.alert != b.alert,
        listener: (context, s) {
          _hide?.cancel();
          // Screen reader users dismiss it themselves.
          if (s.alert == null || MediaQuery.accessibleNavigationOf(context)) {
            return;
          }
          _hide = Timer(const Duration(seconds: 6), _cubit.dismissAlert);
        },
      ),
    ],
    child: Stack(
      children: [
        widget.child,
        BlocBuilder<InboxCubit, InboxState>(
          buildWhen: (a, b) => a.alert != b.alert,
          builder: (_, s) => s.alert == null
              ? const SizedBox.shrink()
              : Align(
                  alignment: Alignment.topCenter,
                  child: SafeArea(child: _banner(s.alert!)),
                ),
        ),
      ],
    ),
  );

  Widget _banner(ActivityAlert alert) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Material(
          color: AppColors.primaryDark,
          elevation: 6,
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: InkWell(
            onTap: () {
              _cubit.dismissAlert();
              widget.onOpen(alert.target);
            },
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md),
              child: Row(
                spacing: 12,
                children: [
                  Icon(switch (alert.target.kind) {
                    AlertKind.newMatch => Icons.handshake_rounded,
                    AlertKind.newMessage => Icons.chat_bubble_rounded,
                    AlertKind.reviewDecided =>
                      Icons.medical_information_rounded,
                  }, color: AppColors.surface),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alert.title,
                            style: AppTypography.body.copyWith(
                              color: AppColors.surface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            alert.body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.surface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Sits above the Navigator, so it can't use a tooltip overlay.
                  IconButton(
                    onPressed: _cubit.dismissAlert,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.surface,
                      semanticLabel: 'Dismiss',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
