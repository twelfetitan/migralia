import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/migraine_entry.dart';
import '../utils/constants.dart';
import '../utils/report_exporter.dart';
import '../widgets/entry_card.dart';
import 'add_entry_screen.dart';

/// Chronological list of all migraine entries with filter and export options.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  final _dbHelper = DatabaseHelper();

  List<MigraineEntry> _allEntries = [];
  List<MigraineEntry> _filteredEntries = [];
  MigraineIntensity? _intensityFilter;
  bool _isLoading = true;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  /// Public refresh method.
  void refresh() => _loadEntries();

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    final entries = await _dbHelper.getAllEntries();
    setState(() {
      _allEntries = entries;
      _applyFilter();
      _isLoading = false;
    });
  }

  void _applyFilter() {
    if (_intensityFilter == null) {
      _filteredEntries = List.from(_allEntries);
    } else {
      _filteredEntries = _allEntries
          .where((e) => e.intensity == _intensityFilter)
          .toList();
    }
  }

  void _setFilter(MigraineIntensity? intensity) {
    setState(() {
      _intensityFilter = intensity;
      _applyFilter();
    });
  }

  Future<void> _deleteEntry(MigraineEntry entry) async {
    await _dbHelper.deleteEntry(entry.id!);
    _loadEntries();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Entrada eliminada'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          action: SnackBarAction(
            label: 'Deshacer',
            textColor: AppColors.primaryLight,
            onPressed: () async {
              await _dbHelper.insertEntry(entry);
              _loadEntries();
            },
          ),
        ),
      );
    }
  }

  Future<void> _openEntry(MigraineEntry entry) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddEntryScreen(existingEntry: entry),
      ),
    );
    if (result == true) _loadEntries();
  }

  Future<void> _exportReport() async {
    if (_allEntries.isEmpty) return;
    setState(() => _isExporting = true);

    final success = await ReportExporter.exportAndShare(_allEntries);

    if (mounted) {
      setState(() => _isExporting = false);
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('No se pudo exportar el reporte'),
            backgroundColor: AppColors.intensityHigh,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return Column(
      children: [
        // Filter bar & export button
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              // Filter chips
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'Todas',
                        isSelected: _intensityFilter == null,
                        onTap: () => _setFilter(null),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ...MigraineIntensity.values.map(
                        (intensity) => Padding(
                          padding:
                              const EdgeInsets.only(right: AppSpacing.sm),
                          child: _FilterChip(
                            label: intensity.label,
                            color: intensity.color,
                            isSelected: _intensityFilter == intensity,
                            onTap: () => _setFilter(intensity),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Export button
              IconButton(
                onPressed: _isExporting ? null : _exportReport,
                icon: _isExporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : const Icon(Icons.description_outlined),
                tooltip: 'Exportar reporte',
                color: AppColors.primary,
              ),
            ],
          ),
        ),

        // Entry count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${_filteredEntries.length} entrada${_filteredEntries.length != 1 ? 's' : ''}',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.7),
              ),
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        // Entry list
        Expanded(
          child: _filteredEntries.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 48,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant
                            .withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _intensityFilter != null
                            ? 'Sin migrañas con esta intensidad'
                            : 'Aún no has registrado migrañas',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant
                              .withValues(alpha: 0.5),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  itemCount: _filteredEntries.length,
                  itemBuilder: (context, index) {
                    final entry = _filteredEntries[index];
                    return EntryCard(
                      entry: entry,
                      onTap: () => _openEntry(entry),
                      onDelete: () => _deleteEntry(entry),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final Color? color;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: isSelected
            ? chipColor.withValues(alpha: 0.15)
            : Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.extraLarge),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.extraLarge),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.extraLarge),
              border: Border.all(
                color: isSelected ? chipColor : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? chipColor
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
