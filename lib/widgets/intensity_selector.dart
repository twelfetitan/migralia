import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// A visual selector with 3 animated buttons for migraine intensity.
///
/// Each button shows an emoji-style icon, the intensity label, and uses
/// the intensity color to communicate severity at a glance.
class IntensitySelector extends StatelessWidget {
  final MigraineIntensity? selected;
  final ValueChanged<MigraineIntensity> onSelected;

  const IntensitySelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: MigraineIntensity.values.map((intensity) {
        final isSelected = selected == intensity;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: _IntensityButton(
              intensity: intensity,
              isSelected: isSelected,
              onTap: () => onSelected(intensity),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _IntensityButton extends StatelessWidget {
  final MigraineIntensity intensity;
  final bool isSelected;
  final VoidCallback onTap;

  const _IntensityButton({
    required this.intensity,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: isSelected
            ? intensity.color.withValues(alpha: 0.15)
            : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(
          color: isSelected ? intensity.color : Colors.transparent,
          width: 2,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: intensity.color.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.md,
              horizontal: AppSpacing.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: isSelected ? 1.2 : 1.0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    intensity.icon,
                    color: isSelected
                        ? intensity.color
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 32,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  intensity.label,
                  style: TextStyle(
                    color: isSelected
                        ? intensity.color
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
