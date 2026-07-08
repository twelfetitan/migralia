import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/migraine_entry.dart';
import '../utils/constants.dart';
import '../widgets/intensity_selector.dart';
import '../widgets/trigger_chip_selector.dart';

/// Screen for adding or editing a migraine entry.
///
/// Features a clean form with date picker, intensity selector,
/// duration slider, trigger chips, and notes field.
class AddEntryScreen extends StatefulWidget {
  /// If provided, the form edits an existing entry instead of creating new.
  final MigraineEntry? existingEntry;

  const AddEntryScreen({super.key, this.existingEntry});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _notesController = TextEditingController();
  final _dbHelper = DatabaseHelper();

  late DateTime _selectedDate;
  MigraineIntensity? _intensity;
  double _durationHours = 2.0;
  bool _trackDuration = false;
  List<String> _selectedTriggers = [];
  bool _isSaving = false;

  bool get _isEditing => widget.existingEntry != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final entry = widget.existingEntry!;
      _selectedDate = entry.date;
      _intensity = entry.intensity;
      _durationHours = entry.durationHours ?? 2.0;
      _trackDuration = entry.durationHours != null;
      _selectedTriggers = List.from(entry.triggers);
      _notesController.text = entry.notes ?? '';
    } else {
      _selectedDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (_intensity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Selecciona la intensidad de la migraña'),
          backgroundColor: AppColors.intensityHigh,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final entry = MigraineEntry(
      id: widget.existingEntry?.id,
      date: _selectedDate,
      intensity: _intensity!,
      durationHours: _trackDuration ? _durationHours : null,
      triggers: _selectedTriggers,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    try {
      if (_isEditing) {
        await _dbHelper.updateEntry(entry);
      } else {
        await _dbHelper.insertEntry(entry);
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      debugPrint('Error guardando migraña: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Error al guardar. Inténtalo de nuevo.'),
            backgroundColor: AppColors.intensityHigh,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
          ),
        );
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, d MMMM yyyy', 'es');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar migraña' : 'Nueva migraña'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date picker
            _SectionTitle(title: 'Fecha', icon: Icons.calendar_today),
            const SizedBox(height: AppSpacing.sm),
            _DateButton(
              dateText: dateFormat.format(_selectedDate),
              onTap: _pickDate,
            ),

            const SizedBox(height: AppSpacing.lg),

            // Intensity
            _SectionTitle(title: 'Intensidad', icon: Icons.speed),
            const SizedBox(height: AppSpacing.sm),
            IntensitySelector(
              selected: _intensity,
              onSelected: (v) => setState(() => _intensity = v),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Duration
            _SectionTitle(title: 'Duración', icon: Icons.timer_outlined),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              value: _trackDuration,
              onChanged: (v) => setState(() => _trackDuration = v),
              title: const Text('Registrar duración'),
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            if (_trackDuration) ...[
              Row(
                children: [
                  Expanded(
                    child: SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor:
                            AppColors.primary.withValues(alpha: 0.15),
                        thumbColor: AppColors.primary,
                        overlayColor: AppColors.primary.withValues(alpha: 0.12),
                      ),
                      child: Slider(
                        value: _durationHours,
                        min: 0.5,
                        max: 72,
                        divisions: 143,
                        label:
                            '${_durationHours.toStringAsFixed(_durationHours % 1 == 0 ? 0 : 1)}h',
                        onChanged: (v) =>
                            setState(() => _durationHours = v),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                    child: Text(
                      '${_durationHours.toStringAsFixed(_durationHours % 1 == 0 ? 0 : 1)} h',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // Triggers
            _SectionTitle(
              title: 'Desencadenantes',
              icon: Icons.flash_on_outlined,
            ),
            const SizedBox(height: AppSpacing.sm),
            TriggerChipSelector(
              selectedTriggers: _selectedTriggers,
              onChanged: (v) => setState(() => _selectedTriggers = v),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Notes
            _SectionTitle(title: 'Notas', icon: Icons.edit_note),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _notesController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Añade detalles sobre tu migraña...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  borderSide: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  borderSide: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withValues(alpha: 0.3),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(
                  _isSaving
                      ? 'Guardando...'
                      : (_isEditing ? 'Actualizar' : 'Guardar migraña'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

/// Section header with icon and title.
class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: AppSpacing.sm),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

/// A tappable button that shows the current selected date.
class _DateButton extends StatelessWidget {
  final String dateText;
  final VoidCallback onTap;

  const _DateButton({required this.dateText, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context)
          .colorScheme
          .surfaceContainerHighest
          .withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_month, color: AppColors.primary),
              const SizedBox(width: AppSpacing.md),
              Text(
                dateText,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.edit_outlined,
                size: 18,
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
