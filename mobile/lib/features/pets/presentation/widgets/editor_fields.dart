import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../pet_labels.dart';

/// Text field that owns its controller and reports every change.
class BoundField extends StatefulWidget {
  const BoundField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.maxLines = 1,
    this.maxLength = 120,
    this.numeric = false,
  });

  final String label;
  final String? value;
  final ValueChanged<String> onChanged;
  final int maxLines;
  final int maxLength;
  final bool numeric;

  @override
  State<BoundField> createState() => _BoundFieldState();
}

class _BoundFieldState extends State<BoundField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextField(
    label: widget.label,
    controller: _controller,
    onChanged: widget.onChanged,
    maxLines: widget.maxLines,
    maxLength: widget.maxLength,
    keyboardType: widget.numeric
        ? TextInputType.number
        : widget.maxLines > 1
        ? TextInputType.multiline
        : TextInputType.text,
    textCapitalization: widget.numeric
        ? TextCapitalization.none
        : TextCapitalization.sentences,
  );
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = value == null
        ? label
        : MaterialLocalizations.of(context).formatShortDate(value!);
    return OutlinedButton.icon(
      icon: const Icon(Icons.calendar_today_outlined, size: 18),
      label: Text(
        text,
        semanticsLabel: value == null ? label : '$label: $text',
      ),
      onPressed: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(1981),
          lastDate: now,
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}

class MissingFields extends StatelessWidget {
  const MissingFields({super.key, required this.fields, required this.onTap});
  final List<String> fields;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Column(
      children: [
        for (final f in fields)
          ListTile(
            leading: const Icon(
              Icons.radio_button_unchecked_rounded,
              color: AppColors.warning,
            ),
            title: Text(petLabel(f)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => onTap(f),
          ),
      ],
    ),
  );
}
