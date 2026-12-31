import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/media/private_image.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_status.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/form_parts.dart';
import '../../../authentication/presentation/bloc/session_cubit.dart';
import '../../../authentication/presentation/bloc/session_state.dart';
import '../../domain/pet.dart';
import '../bloc/pets_cubit.dart';
import '../widgets/pet_widgets.dart';
import '../widgets/review_step.dart';

class HealthRecordPage extends StatefulWidget {
  const HealthRecordPage({
    super.key,
    required this.petId,
    required this.recordId,
  });
  final String petId;
  final String recordId;

  @override
  State<HealthRecordPage> createState() => _HealthRecordPageState();
}

class _HealthRecordPageState extends State<HealthRecordPage> {
  late final _cubit = context.read<PetsCubit>();
  HealthRecord? _removing;

  @override
  void initState() {
    super.initState();
    // Reviewers may have decided since the list loaded.
    if (_cubit.state.pets != null) _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final consented = session is SignedIn && session.user.healthConsentGranted;
    return BlocBuilder<PetsCubit, PetsState>(
      builder: (context, state) {
        final pet = state.pets?.where((p) => p.id == widget.petId).firstOrNull;
        final record =
            pet?.healthRecords
                .where((r) => r.id == widget.recordId)
                .firstOrNull ??
            _removing;
        if (pet != null && record != null) {
          return _body(
            pet,
            record,
            busy: state.busy.contains(pet.id),
            editable: consented && pet.status != PetStatus.suspended,
            consented: consented,
          );
        }
        return Scaffold(
          appBar: AppBar(),
          body: switch (state) {
            PetsState(loadFailure: final f?) => AppErrorState(
              failure: f,
              onRetry: _cubit.load,
            ),
            PetsState(pets: null) => const AppLoadingState(),
            _ => AppEmptyState(
              icon: Icons.description_outlined,
              title: 'Record not found',
              message: 'This record may have been deleted.',
              actionLabel: 'Back to My Pets',
              onAction: () => context.go(AppRoutes.myPets),
            ),
          },
        );
      },
    );
  }

  Widget _body(
    Pet pet,
    HealthRecord r, {
    required bool busy,
    required bool editable,
    required bool consented,
  }) {
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return AppPage(
      title: r.name,
      appBarActions: [
        if (r.inReview)
          IconButton(
            tooltip: 'Check for updates',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: busy ? null : _cubit.load,
          ),
        if (editable)
          IconButton(
            tooltip: 'Edit record',
            icon: const Icon(Icons.edit_outlined),
            onPressed: busy ? null : () => _edit(r),
          ),
      ],
      actions: [
        if (editable && r.canRequestReview)
          AppButton(
            label: r.verification == 'not_submitted'
                ? 'Request verification'
                : 'Request again',
            icon: Icons.verified_outlined,
            isLoading: busy,
            onPressed: () => _request(r),
          ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: busy ? null : () => _remove(r),
          child: const Text('Delete record'),
        ),
      ],
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.smd,
            children: [
              Text(recordMeta(context, r), style: muted),
              RecordStatus(r),
              if (r.notes case final notes?)
                Text(notes, style: AppTypography.body),
              if (editable || r.shared) ...[
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: IconTile(
                    r.shared
                        ? Icons.visibility_outlined
                        : Icons.lock_outline_rounded,
                  ),
                  subtitle: Text(
                    r.shared
                        ? 'Other owners can see this summary'
                        : 'Only you can see this',
                  ),
                  title: const Text('Share in Discover'),
                  value: r.shared,
                  onChanged: busy
                      ? null
                      : (on) => _cubit.shareRecord(pet.id, r.id, on),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (!consented) ...[
          const AppBanner(
            message: 'Turn on health records consent in Profile to add documents or request verification.',
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        FormSection(
          title: 'Verification',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.smd,
            children: [
              AppCard(child: VerificationTimeline(r)),
              ?_outcome(r),
            ],
          ),
        ),
        FormSection(
          title: 'Documents',
          note: 'Only you and our reviewers can see these.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              if (r.documents.isNotEmpty)
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final (i, d) in r.documents.indexed)
                      _DocumentTile(
                        document: d,
                        number: i + 1,
                        onRemove: busy ? null : () => _removeDocument(r, d),
                      ),
                  ],
                )
              else if (!editable)
                Text('No documents.', style: muted),
              if (editable && r.documents.length < maxRecordDocuments)
                AppButton(
                  label: 'Add document photo',
                  icon: Icons.add_a_photo_outlined,
                  variant: AppButtonVariant.secondary,
                  isLoading: busy && !r.canRequestReview,
                  onPressed: busy
                      ? null
                      : () async {
                          if (await _confirmReset(r)) {
                            await _cubit.addDocument(pet.id, r.id);
                          }
                        },
                ),
              if (editable && r.documents.isEmpty)
                Text('Add one to request verification.', style: muted),
            ],
          ),
        ),
      ],
    );
  }

  Widget? _outcome(HealthRecord r) {
    final review = r.review;
    String date(DateTime d) =>
        MaterialLocalizations.of(context).formatShortDate(d);
    final reason = review?.reason;
    final (tone, lines) = switch (r.verification) {
      'submitted' || 'under_review' => (
        AppTone.info,
        ['A reviewer will check your documents against this record.'],
      ),
      'verified' => (
        AppTone.success,
        [
          if (review?.decidedAt case final d?) 'Reviewed ${date(d)}.',
          if (review?.expiresAt case final d?) 'Valid until ${date(d)}.',
          verifiedMeaning,
        ],
      ),
      'rejected' || 'revoked' => (
        AppTone.warning,
        [
          reason ?? 'This record couldn’t be verified.',
          'Other owners see it as owner provided.',
        ],
      ),
      'expired' => (
        AppTone.warning,
        [
          review?.expiresAt == null
              ? 'This verification has expired.'
              : 'This verification expired on ${date(review!.expiresAt!)}.',
        ],
      ),
      _ => (AppTone.info, <String>[]),
    };
    return lines.isEmpty
        ? null
        : AppBanner(tone: tone, message: lines.join(' '));
  }

  Future<bool> _confirmReset(HealthRecord r) async =>
      !r.losesReview ||
      await showAppConfirmDialog(
        context,
        title: 'Change this record?',
        message: r.isVerified
            ? 'Changes remove its verification. You can request it again.'
            : 'Changes cancel the pending review. You can request it again.',
        confirmLabel: 'Continue',
      );

  Future<void> _edit(HealthRecord r) async {
    if (!await _confirmReset(r)) return;
    final types = await _cubit.recordTypes(r.type);
    if (!mounted) return;
    final edited = await showAppSheet<HealthRecord>(
      context,
      title: 'Edit health record',
      child: RecordForm(types: types, initial: r),
    );
    if (edited != null) await _cubit.updateRecord(widget.petId, edited);
  }

  Future<void> _request(HealthRecord r) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Request verification?',
      message: 'A reviewer will see this record and its documents to check that they match.',
      confirmLabel: 'Send request',
    );
    if (ok) await _cubit.requestVerification(widget.petId, r.id);
  }

  Future<void> _removeDocument(HealthRecord r, RecordDocument d) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Remove this document?',
      message: r.losesReview
          ? 'The file will be deleted and this record’s verification reset.'
          : 'The file will be deleted.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (ok) await _cubit.removeDocument(widget.petId, r.id, d.id);
  }

  Future<void> _remove(HealthRecord r) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Delete this record?',
      message: '“${r.name}” and its documents will be deleted.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final router = GoRouter.of(context);
    _removing = r; // Keeps the page steady while it closes.
    if (!await _cubit.removeRecord(widget.petId, r.id)) {
      _removing = null;
    } else if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.pet(widget.petId));
    }
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({
    required this.document,
    required this.number,
    this.onRemove,
  });
  final RecordDocument document;
  final int number;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        button: true,
        label: 'View document $number',
        excludeSemantics: true,
        onTap: () => _view(context),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.input),
          child: SizedBox.square(
            dimension: 104,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PrivateImage(
                  path: document.url,
                  label: 'Document $number',
                  fallback: Icons.description_outlined,
                ),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: () => _view(context)),
                ),
              ],
            ),
          ),
        ),
      ),
      IconButton(
        tooltip: 'Remove document $number',
        icon: const Icon(Icons.delete_outline_rounded),
        onPressed: onRemove,
      ),
    ],
  );

  void _view(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text('Document $number')),
        body: SafeArea(
          child: InteractiveViewer(
            maxScale: 5,
            child: PrivateImage(
              path: document.url,
              label: 'Document $number',
              fallback: Icons.description_outlined,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    ),
  );
}
