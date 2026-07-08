import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// A horizontal wrap of selectable chips for migraine triggers.
///
/// Each trigger shows a descriptive icon and supports multi-selection.
class TriggerChipSelector extends StatelessWidget {
  final List<String> selectedTriggers;
  final ValueChanged<List<String>> onChanged;

  const TriggerChipSelector({
    super.key,
    required this.selectedTriggers,
    required this.onChanged,
  });

  void _toggle(String trigger) {
    final updated = List<String>.from(selectedTriggers);
    if (updated.contains(trigger)) {
      updated.remove(trigger);
    } else {
      updated.add(trigger);
    }
    onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: Triggers.all.map((trigger) {
        final isSelected = selectedTriggers.contains(trigger);
        return AnimatedScale(
          scale: isSelected ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: FilterChip(
            selected: isSelected,
            label: Text(trigger),
            avatar: Icon(
              Triggers.iconFor(trigger),
              size: 18,
              color: isSelected
                  ? AppColors.primaryDark
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            selectedColor: AppColors.primaryLight.withValues(alpha: 0.3),
            checkmarkColor: AppColors.primaryDark,
            side: BorderSide(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : Theme.of(context).dividerColor,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.extraLarge),
            ),
            onSelected: (_) => _toggle(trigger),
          ),
        );
      }).toList(),
    );
  }
}
