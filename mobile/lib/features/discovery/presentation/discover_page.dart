import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/accessibility/reduced_motion.dart';
import '../../../core/media/private_image.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/form_parts.dart';
import '../../matches/domain/pet_match.dart';
import '../../matches/presentation/match_moment.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/bloc/pets_cubit.dart';
import '../../pets/presentation/pet_labels.dart';
import '../domain/discovery.dart';
import 'candidate_page.dart';
import 'discovery_cubit.dart';
import 'filter_sheet.dart';
import 'swipe_deck.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  late final _cubit = context.read<DiscoveryCubit>();

  @override
  void initState() {
    super.initState();
    if (context.read<PetsCubit>().state.pets case final pets?) {
      _cubit.sync(pets);
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<PetsCubit, PetsState>(
        listenWhen: (a, b) => b.pets != null && a.pets != b.pets,
        listener: (_, s) => _cubit.sync(s.pets!),
      ),
      BlocListener<DiscoveryCubit, DiscoveryState>(
        listenWhen: (a, b) =>
            b.actionFailure != null && a.actionFailure != b.actionFailure,
        listener: (context, s) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(s.actionFailure.summary!)));
          _cubit.clearActionFailure();
        },
      ),
      BlocListener<DiscoveryCubit, DiscoveryState>(
        listenWhen: (a, b) => b.newMatch != null && a.newMatch != b.newMatch,
        listener: (context, s) async {
          final router = GoRouter.of(context);
          _cubit.clearMatch();
          final match = s.newMatch!;
          final sayHello = await showMatchMoment(
            context,
            match,
            ownPhoto: s.pet?.photos.firstOrNull?.thumbnailUrl,
          );
          if (sayHello) router.push(AppRoutes.chat(match.id));
        },
      ),
    ],
    child: BlocBuilder<DiscoveryCubit, DiscoveryState>(
      builder: (context, state) {
        final pets = context.watch<PetsCubit>().state;
        final count = state.filters.activeCount;
        return Scaffold(
          appBar: TabHeader(
            'Discover',
            leading: switch ((state.pet, pets)) {
              (final pet?, PetsState(loadFailure: null, pets: final all?)) =>
                _PetSwitcher(
                  pet: pet,
                  options: all.where((p) => p.activeModes.isNotEmpty).toList(),
                  onSelected: _cubit.selectPet,
                ),
              _ => null,
            },
            actions: [
              if (state.catalog != null && state.candidates != null)
                Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.sm),
                  child: IconButton.filledTonal(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.hairline),
                    ),
                    tooltip: count == 0 ? 'Filters' : 'Filters, $count on',
                    onPressed: state.busy ? null : () => _openFilters(state),
                    icon: ExcludeSemantics(
                      child: Badge.count(
                        count: count,
                        isLabelVisible: count > 0,
                        child: const Icon(Icons.tune_rounded),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: switch (pets) {
            PetsState(loadFailure: final f?) => AppErrorState(
              failure: f,
              onRetry: context.read<PetsCubit>().load,
            ),
            PetsState(pets: null) => const AppLoadingState(),
            _ when state.pet == null => AppEmptyState(
              icon: Icons.pets_outlined,
              title: 'No active pets',
              message: 'Activate a pet and turn on a mode to start exploring.',
              actionLabel: 'Go to My Pets',
              onAction: () => context.go(AppRoutes.myPets),
            ),
            PetsState(pets: _?) => _content(state),
          },
        );
      },
    ),
  );

  bool get _largeText => context.largeText;

  Widget _content(DiscoveryState state) {
    final pet = state.pet!;
    final mode = state.mode!;
    final candidates = state.candidates ?? const <Candidate>[];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.2,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                  vertical: AppSpacing.xs,
                ),
                child: AppSegmented<PetMode>(
                  options: pet.activeModes.toList(),
                  value: mode,
                  labelOf: (m) => m.label,
                  color: mode.style.solid,
                  onColor: mode.style.onSolid,
                  onChanged: _cubit.selectMode,
                ),
              ),
            ),
            // At large text sizes the deck needs the room; Filters has the same action.
            if (!pet.hasLocation && state.candidates != null && !_largeText)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: TextButton.icon(
                    onPressed: state.busy ? null : _cubit.useMyLocation,
                    icon: const Icon(Icons.my_location_rounded),
                    label: Text(
                      state.busy
                          ? 'Please wait…'
                          : 'Use my location to search nearby',
                    ),
                  ),
                ),
              ),
            Expanded(child: _body(state, candidates)),
          ],
        ),
      ),
    );
  }

  Widget _body(DiscoveryState state, List<Candidate> candidates) {
    const padding = EdgeInsets.fromLTRB(
      AppSpacing.page,
      AppSpacing.sm,
      AppSpacing.page,
      AppSpacing.md,
    );
    if (state.loadFailure case final f?) {
      return AppErrorState(failure: f, onRetry: _cubit.load);
    }
    if (state.candidates == null || (candidates.isEmpty && state.busy)) {
      return Semantics(
        label: 'Loading',
        liveRegion: true,
        child: const Padding(
          padding: padding,
          child: AppSkeleton(height: double.infinity, radius: AppRadius.card),
        ),
      );
    }
    if (candidates.isEmpty) return _empty(state);
    final pet = state.pet!;
    final mode = state.mode!;
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.smd,
        children: [
          if (!_largeText)
            Semantics(
              liveRegion: true,
              container: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Icon(mode.icon, size: 18, color: mode.style.ink),
                    Expanded(
                      child: Text(
                        switch (mode) {
                          PetMode.breeding => 'Results compare profiles only. Consult a veterinarian before breeding.',
                          PetMode.playdate =>
                            'Meet somewhere public and supervise play.',
                          PetMode.companion =>
                            'Arrange a gradual, supervised introduction.',
                        },
                        style: AppTypography.caption.copyWith(
                          color: mode.style.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: FadeSlideIn(
              key: ValueKey('${pet.id}.${mode.name}'),
              child: SwipeDeck(
                candidates: candidates,
                mode: mode,
                onSwipe: _cubit.swipe,
                onOpen: (c) async {
                  final CandidateArgs args = (
                    candidate: c,
                    mode: mode,
                    petName: pet.name,
                  );
                  final action = await context.push<SwipeAction>(
                    AppRoutes.candidate(c.id),
                    extra: args,
                  );
                  if (action != null) await _cubit.swipe(c, action);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(DiscoveryState state) {
    final filtered = state.filters.activeCount > 0;
    final (title, message) = switch (state.mode!) {
      PetMode.breeding => (
        'No breeding matches yet',
        'We couldn’t find suitable profiles nearby. Try a wider distance or check back later.',
      ),
      PetMode.playdate => (
        'No playdate matches yet',
        'No nearby playmates just yet. Try a wider distance or check back later.',
      ),
      PetMode.companion => (
        'No companions yet',
        'No nearby companions just yet. Try a wider distance or check back later.',
      ),
    };
    return AppEmptyState(
      icon: state.mode!.icon,
      title: title,
      message: message,
      actionLabel: filtered ? 'Clear filters' : 'Refresh',
      onAction: filtered
          ? () => _cubit.applyFilters(const DiscoveryFilters())
          : _cubit.load,
    );
  }

  Future<void> _openFilters(DiscoveryState state) async {
    final filters = await showAppSheet<DiscoveryFilters>(
      context,
      title: 'Filters',
      child: FilterSheet(
        initial: state.filters,
        pet: state.pet!,
        mode: state.mode!,
        catalog: state.catalog!,
        defaultDistanceKm: state.defaultDistanceKm,
        onLocate: _cubit.useMyLocation,
      ),
    );
    if (filters != null && filters != state.filters) {
      await _cubit.applyFilters(filters);
    }
  }
}

class _PetSwitcher extends StatelessWidget {
  const _PetSwitcher({
    required this.pet,
    required this.options,
    required this.onSelected,
  });

  final Pet pet;
  final List<Pet> options;
  final ValueChanged<Pet> onSelected;

  @override
  Widget build(BuildContext context) {
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.smd,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: PrivateImage(
                path: pet.photos.firstOrNull?.thumbnailUrl,
                label: '',
                fallback: Icons.pets_outlined,
              ),
            ),
          ),
        ),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: 'For ',
              style: AppTypography.h2.copyWith(color: AppColors.textSecondary),
              children: [
                TextSpan(
                  text: pet.name,
                  style: AppTypography.h2.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (options.length > 1) const Icon(Icons.expand_more_rounded),
      ],
    );
    if (options.length < 2) return label;
    return PopupMenuButton<Pet>(
      tooltip: 'Switch pet',
      initialValue: pet,
      position: PopupMenuPosition.under,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final p in options) PopupMenuItem(value: p, child: Text(p.name)),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.minTouchTarget,
          minWidth: AppSpacing.minTouchTarget,
        ),
        child: label,
      ),
    );
  }
}
