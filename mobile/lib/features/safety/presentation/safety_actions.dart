import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/errors/failure.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/form_parts.dart';
import '../domain/safety.dart';
import 'safety_cubit.dart';

const _blockEffect =
    'You won’t see each other’s pets, and any matches and chats between you end for good. They won’t be notified.';

/// Overflow menu with Report and Block. [onBlocked] leaves the screen.
class SafetyMenu extends StatelessWidget {
  const SafetyMenu({
    super.key,
    required this.subject,
    required this.ownerName,
    required this.onBlocked,
    this.extra = const [],
  });
  final SafetySubject subject;
  final String ownerName;
  final VoidCallback onBlocked;
  final List<PopupMenuEntry<void>> extra;

  @override
  Widget build(BuildContext context) => PopupMenuButton<void>(
    tooltip: 'More options',
    itemBuilder: (_) => [
      ...extra,
      PopupMenuItem(
        onTap: () => reportOwner(
          context,
          subject: subject,
          ownerName: ownerName,
          onBlocked: onBlocked,
        ),
        child: Text('Report $ownerName'),
      ),
      PopupMenuItem(
        onTap: () => _block(context),
        child: Text('Block $ownerName'),
      ),
    ],
  );

  Future<void> _block(BuildContext context) async {
    final cubit = context.read<SafetyCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showAppConfirmDialog(
      context,
      title: 'Block $ownerName?',
      message: _blockEffect,
      confirmLabel: 'Block',
      destructive: true,
    );
    if (!ok) return;
    final failure = await cubit.block(subject);
    if (failure == null) onBlocked();
    _toast(messenger, failure.summary ?? '$ownerName is blocked.');
  }
}

void _toast(ScaffoldMessengerState messenger, String text) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

Future<void> reportOwner(
  BuildContext context, {
  required SafetySubject subject,
  required String ownerName,
  required VoidCallback onBlocked,
}) async {
  final cubit = context.read<SafetyCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final blocked = await showAppSheet<bool>(
    context,
    title: subject.type == SubjectType.message
        ? 'Report message'
        : 'Report $ownerName',
    child: _ReportForm(cubit: cubit, subject: subject, ownerName: ownerName),
  );
  if (blocked == null) return;
  if (blocked) onBlocked();
  _toast(
    messenger,
    blocked
        ? 'Report sent and $ownerName is blocked.'
        : 'Report sent. Our moderators will review it.',
  );
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({
    required this.cubit,
    required this.subject,
    required this.ownerName,
  });
  final SafetyCubit cubit;
  final SafetySubject subject;
  final String ownerName;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _details = TextEditingController();
  ReportReason? _reason;
  bool _block = false;
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final block = _block;
    final failure = await widget.cubit.report((
      subject: widget.subject,
      reason: _reason!,
      details: _details.text,
      block: block,
    ));
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(block);
    } else {
      setState(() {
        _busy = false;
        _failure = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      Text(
        '${widget.ownerName} won’t know who reported them.',
        style: AppTypography.bodySmall,
      ),
      ChoiceWrap(
        choices: [for (final r in ReportReason.values) r.name],
        selected: {?_reason?.name},
        labelOf: (c) => ReportReason.values.byName(c).label,
        onToggle: (c, _) =>
            setState(() => _reason = ReportReason.values.byName(c)),
      ),
      if (_reason == ReportReason.animalAbuse)
        const AppBanner(
          message: 'If an animal is in immediate danger, contact your local authorities or animal welfare group now.',
          tone: AppTone.warning,
        ),
      AppTextField(
        label: 'Details (optional)',
        controller: _details,
        maxLines: 4,
        maxLength: 1000,
        textCapitalization: TextCapitalization.sentences,
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text('Also block ${widget.ownerName}'),
        subtitle: _block ? const Text(_blockEffect) : null,
        value: _block,
        onChanged: (v) => setState(() => _block = v ?? false),
      ),
      if (_failure != null) FailureBanner(_failure),
      AppButton(
        label: 'Send report',
        isLoading: _busy,
        onPressed: _reason == null ? null : _submit,
      ),
    ],
  );
}
