import 'package:flutter/material.dart';

import '../../../../core/utils/date_utils.dart';
import '../../../widgets/common/app_text_field.dart';

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.lastDate,
    this.firstDate,
    this.errorText,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime lastDate;
  final DateTime? firstDate;
  final String? errorText;

  Future<void> _pick(BuildContext context) async {
    final last = AppDateUtils.dateOnly(lastDate);
    var first = firstDate == null
        ? DateTime(2000)
        : AppDateUtils.dateOnly(firstDate!);
    if (first.isAfter(last)) first = last;
    var initial = value == null ? last : AppDateUtils.dateOnly(value!);
    if (initial.isAfter(last)) initial = last;
    if (initial.isBefore(first)) initial = first;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final text = value == null ? '' : AppDateUtils.format(value!);
    return AppTextField(
      key: ValueKey('date-$label-$text'),
      label: label,
      initialValue: text,
      hint: 'Select date',
      readOnly: true,
      errorText: errorText,
      prefixIcon: Icons.calendar_today_outlined,
      onTap: () => _pick(context),
    );
  }
}