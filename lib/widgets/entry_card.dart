import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/migraine_entry.dart';
import '../utils/constants.dart';

/// Displays a single migraine entry as a card in the history list.
///
/// Shows the date, intensity indicator, triggers as chips, and a preview
/// of the notes. Supports tap to view/edit and swipe to delete.
class EntryCard extends StatelessWidget {
  final MigraineEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const EntryCard({
    super.key,
    required this.entry,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM yyyy', 'es');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget card = Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                // Intensity indicator
                _IntensityDot(intensity: entry.intensity),
                const SizedBox(width: AppSpacing.md),
                // Entry details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              dateFormat.format(entry.date),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color:
                                    Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: entry.intensity.color.withValues(alpha: 0.15),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.extraLarge),
                            ),
                            child: Text(
                              entry.intensity.label,
                              style: TextStyle(
                                color: entry.intensity.color,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (entry.durationHours != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 14,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${entry.durationHours!.toStringAsFixed(entry.durationHours! % 1 == 0 ? 0 : 1)} horas',
                              style: TextStyle(
                                fontSize: 13,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (entry.triggers.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: entry.triggers
                              .take(3)
                              .map((t) => _TriggerMiniChip(label: t))
                              .toList(),
                        ),
                      ],
                      if (entry.notes != null && entry.notes!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          entry.notes!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant
                                .withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (onDelete != null) {
      card = Dismissible(
        key: ValueKey(entry.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDelete!(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: AppSpacing.lg),
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.intensityHigh.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: const Icon(Icons.delete_outline, color: AppColors.intensityHigh),
        ),
        child: card,
      );
    }

    return card;
  }
}

class _IntensityDot extends StatelessWidget {
  final MigraineIntensity intensity;

  const _IntensityDot({required this.intensity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            intensity.color.withValues(alpha: 0.3),
            intensity.color.withValues(alpha: 0.1),
          ],
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(intensity.icon, color: intensity.color, size: 24),
      ),
    );
  }
}

class _TriggerMiniChip extends StatelessWidget {
  final String label;

  const _TriggerMiniChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.extraLarge),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, color: AppColors.primary),
      ),
    );
  }
}
