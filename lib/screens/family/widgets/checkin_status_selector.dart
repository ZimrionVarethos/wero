import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

class CheckinStatusSelector extends StatelessWidget {
  const CheckinStatusSelector({
    super.key,
    required this.selectedStatus,
    this.onChanged,
  });
  final String selectedStatus;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final option in const [
        ('SAFE', 'Saya Aman', WeroIcons.check_circle_outline),
        ('EVACUATING', 'Mengungsi', WeroIcons.directions_walk),
        ('NEED_HELP', 'Butuh Bantuan', WeroIcons.help_outline),
      ])
        ChoiceChip(
          showCheckmark: false,
          selected: selectedStatus == option.$1,
          avatar: Icon(option.$3, size: 17),
          label: Text(option.$2),
          onSelected: onChanged == null ? null : (_) => onChanged!(option.$1),
        ),
    ],
  );
}
