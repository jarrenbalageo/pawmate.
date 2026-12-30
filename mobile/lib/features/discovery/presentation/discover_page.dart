import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/form_parts.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/bloc/pets_cubit.dart';
import '../../pets/presentation/pet_labels.dart';
import '../domain/discovery.dart';
import 'candidate_page.dart';
import 'candidate_widgets.dart';
import 'discovery_cubit.dart';
import 'filter_sheet.dart';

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
    ],
    child: BlocBuilder<DiscoveryCubit, DiscoveryState>(
      builder: (context, state) {
        final pets = context.watch<PetsCubit>().state;
        final count = state.filters.activeCount;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Discover'),
            actions: [
              if (state.catalog != null && state.candidates != null)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: IconButton(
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
            PetsState(pets: final all?) => _content(state, all),
          },
        );
      },
    ),
  );

  Widget _content(DiscoveryState state, List<Pet> all) {
    final pet = state.pet!;
    final mode = state.mode!;
    final candidates = state.candidates ?? const <Candidate>[];
    final eligible = all.where((p) => p.activeModes.isNotEmpty).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.3,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                  vertical: AppSpacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PetSwitcher(
                      pet: pet,
                      options: eligible,
                      onSelected: _cubit.selectPet,
                    ),
                    ChoiceWrap(
                      choices: [for (final m in pet.activeModes) m.name],
                      selected: {mode.name},
                      labelOf: petLabel,
                      onToggle: (m, _) =>
                          _cubit.selectMode(PetMode.values.byName(m)),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _cubit.load,
                child: CustomScrollView(
                  key: ValueKey('${pet.id}.${mode.name}'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        AppSpacing.sm,
                        AppSpacing.page,
                        AppSpacing.md,
                      ),
                      sliver: SliverList.list(
                        children: [
                          if (candidates.isNotEmpty) ...[
                            AppBanner(
                              tone: mode == PetMode.breeding
                                  ? AppTone.info
                                  : mode.tone,
                              icon: mode.icon,
                              message: switch (mode) {
                                PetMode.breeding => 'Results compare profiles only. Consult a veterinarian before breeding.',
                                PetMode.playdate =>
                                  'Meet somewhere public and supervise play.',
                                PetMode.companion =>
                                  'Arrange a gradual, supervised introduction.',
                              },
                            ),
                          ],
                          if (!pet.hasLocation && state.candidates != null)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                onPressed: state.busy
                                    ? null
                                    : _cubit.useMyLocation,
                                icon: const Icon(Icons.my_location_rounded),
                                label: Text(
                                  state.busy
                                      ? 'Please wait…'
                                      : 'Use my location to search nearby',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (state.loadFailure case final f?)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: AppErrorState(failure: f, onRetry: _cubit.load),
                      )
                    else if (state.candidates == null)
                      SliverToBoxAdapter(
                        child: Semantics(
                          label: 'Loading',
                          liveRegion: true,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.page,
                            ),
                            child: AppSkeleton(
                              height: 360,
                              radius: AppRadius.card,
                            ),
                          ),
                        ),
                      )
                    else if (candidates.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _empty(state),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          0,
                          AppSpacing.page,
                          AppSpacing.page,
                        ),
                        sliver: SliverList.separated(
                          itemCount:
                              candidates.length + (state.hasMore ? 1 : 0),
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, i) {
                            if (i == candidates.length) {
                              return AppButton(
                                label: 'Show more',
                                variant: AppButtonVariant.secondary,
                                isLoading: state.busy,
                                onPressed: _cubit.loadMore,
                              );
                            }
                            final c = candidates[i];
                            final CandidateArgs args = (
                              candidate: c,
                              mode: mode,
                              petName: pet.name,
                            );
                            return CandidateCard(
                              key: ValueKey(c.id),
                              candidate: c,
                              mode: mode,
                              onTap: () => context.push<void>(
                                AppRoutes.candidate(c.id),
                                extra: args,
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
    final label = Text('For ${pet.name}', overflow: TextOverflow.ellipsis);
    if (options.length < 2) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppStatusChip(
          label: 'For ${pet.name}',
          icon: Icons.pets_outlined,
        ),
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: PopupMenuButton<Pet>(
        tooltip: 'Switch pet',
        initialValue: pet,
        onSelected: onSelected,
        itemBuilder: (_) => [
          for (final p in options) PopupMenuItem(value: p, child: Text(p.name)),
        ],
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              const Icon(Icons.pets_outlined, size: 20),
              Flexible(child: label),
              const Icon(Icons.expand_more_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
