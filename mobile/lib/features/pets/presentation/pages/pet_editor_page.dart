import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/form_parts.dart';
import '../../domain/pet.dart';
import '../bloc/pet_editor_cubit.dart';
import '../widgets/editor_steps.dart';
import '../widgets/review_step.dart';

class PetEditorPage extends StatelessWidget {
  const PetEditorPage({super.key});

  void _close(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.myPets);

  Future<void> _confirmClose(BuildContext context) async {
    final discard = await showAppConfirmDialog(
      context,
      title: 'Discard changes?',
      message: 'Changes on this step haven’t been saved.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      destructive: true,
    );
    if (discard && context.mounted) _close(context);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetEditorCubit>();
    return BlocConsumer<PetEditorCubit, PetEditorState>(
      listenWhen: (a, b) => !a.done && b.done,
      listener: (context, _) => _close(context),
      builder: (context, state) {
        if (state.catalog == null) {
          return Scaffold(
            appBar: AppBar(),
            body: state.loadFailure == null
                ? const AppLoadingState()
                : AppErrorState(
                    failure: state.loadFailure!,
                    onRetry: cubit.load,
                  ),
          );
        }
        final first = state.step == PetStep.basics;
        return PopScope(
          canPop: first && !state.hasUnsavedChanges,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            first ? _confirmClose(context) : cubit.back();
          },
          child: Scaffold(
            appBar: AppBar(
              leading: first
                  ? CloseButton(
                      onPressed: () => state.hasUnsavedChanges
                          ? _confirmClose(context)
                          : _close(context),
                    )
                  : BackButton(onPressed: cubit.back),
              title: Text(
                'Step ${state.step.index + 1} of ${PetStep.values.length}',
                style: AppTypography.bodySmall,
              ),
              actions: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.45,
                  ),
                  child: TextButton(
                    onPressed: state.busy
                        ? null
                        : () => cubit.finish(activate: false),
                    child: const Text(
                      'Save and exit',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.page,
                  ),
                  child: ProgressBar(
                    value: (state.step.index + 1) / PetStep.values.length,
                    label: 'Setup progress',
                  ),
                ),
              ),
            ),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          key: ValueKey(state.step),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.all(AppSpacing.page),
                          child: FadeSlideIn(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    state.step.title,
                                    style: AppTypography.h1,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                switch (state.step) {
                                  PetStep.basics => BasicsStep(state),
                                  PetStep.breed => BreedStep(state),
                                  PetStep.age => AgeStep(state),
                                  PetStep.traits => TraitsStep(state),
                                  PetStep.modes => ModesStep(state),
                                  PetStep.details => DetailsStep(state),
                                  PetStep.review => ReviewStep(state),
                                },
                              ],
                            ),
                          ),
                        ),
                      ),
                      _footer(cubit, state),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _footer(PetEditorCubit cubit, PetEditorState state) {
    final pet = state.saved;
    final canActivate =
        pet.isComplete &&
        (pet.status == PetStatus.draft || pet.status == PetStatus.paused);
    final (label, action) = switch (state.step) {
      PetStep.review when canActivate => (
        'Activate profile',
        () => cubit.finish(activate: true),
      ),
      PetStep.review => (
        pet.isComplete ? 'Done' : 'Finish later',
        () => cubit.finish(activate: false),
      ),
      _ => ('Continue', cubit.next),
    };
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.page,
          vertical: 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FailureBanner(state.failure),
            AppButton(label: label, isLoading: state.busy, onPressed: action),
          ],
        ),
      ),
    );
  }
}
