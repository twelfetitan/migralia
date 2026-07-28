import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/migraine_entry.dart';
import '../utils/constants.dart';
import '../widgets/name_dialog.dart';
import '../widgets/stat_card.dart';
import 'add_entry_screen.dart';
import 'calendar_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

/// Main screen with bottom navigation and a FAB to add new migraines.
///
/// Contains four tabs: Dashboard, Calendar, Statistics, and History.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final _calendarKey = GlobalKey<CalendarScreenState>();
  final _statsKey = GlobalKey<StatisticsScreenState>();
  final _historyKey = GlobalKey<HistoryScreenState>();

  final _dbHelper = DatabaseHelper();

  // Dashboard data
  int _thisMonthCount = 0;
  int? _daysSinceLast;
  MigraineEntry? _lastEntry;
  bool _dashboardLoading = true;

  // User name
  String? _userName;

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadDashboard();
  }

  Future<void> _loadUserName() async {
    final name = await _dbHelper.getUserName();
    if (name == null || name.trim().isEmpty) {
      // Wait until the widget is built before showing the dialog
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showNameDialog(dismissible: false);
      });
    } else {
      setState(() => _userName = name);
    }
  }

  Future<void> _showNameDialog({bool dismissible = true}) async {
    final result = await showNameDialog(
      context,
      currentName: _userName,
      dismissible: dismissible,
    );

    if (result != null && result.isNotEmpty) {
      await _dbHelper.setUserName(result);
      setState(() => _userName = result);
    }
  }

  Future<void> _loadDashboard() async {
    setState(() => _dashboardLoading = true);
    final now = DateTime.now();
    final count = await _dbHelper.getCountForMonth(now.year, now.month);
    final daysSince = await _dbHelper.getDaysSinceLastMigraine();
    final entries = await _dbHelper.getAllEntries();

    setState(() {
      _thisMonthCount = count;
      _daysSinceLast = daysSince;
      _lastEntry = entries.isNotEmpty ? entries.first : null;
      _dashboardLoading = false;
    });
  }

  Future<void> _addEntry() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddEntryScreen()),
    );
    if (result == true) {
      _refreshAll();
    }
  }

  void _refreshAll() {
    _loadDashboard();
    _calendarKey.currentState?.refresh();
    _statsKey.currentState?.refresh();
    _historyKey.currentState?.refresh();
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    // Reload the user name in case it was changed in settings
    final name = await _dbHelper.getUserName();
    setState(() => _userName = name);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildDashboard(),
      CalendarScreen(key: _calendarKey),
      StatisticsScreen(key: _statsKey),
      HistoryScreen(key: _historyKey),
    ];

    final titles = ['Migralia', 'Calendario', 'Estadísticas', 'Historial'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_currentIndex],
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: _currentIndex != 0,
        actions: _currentIndex == 0
            ? [
                IconButton(
                  onPressed: _refreshAll,
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Actualizar',
                ),
                IconButton(
                  onPressed: _openSettings,
                  icon: const Icon(Icons.settings_rounded),
                  tooltip: 'Ajustes',
                ),
              ]
            : null,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEntry,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Registrar',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 4,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendario',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Estadísticas',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Historial',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    if (_dashboardLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final now = DateTime.now();
    final monthName = DateFormat.MMMM('es').format(now);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting
          Text(
            _userName != null ? '¡Hola, $_userName!' : '¡Hola!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Tu resumen de $monthName',
            style: TextStyle(
              fontSize: 15,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Quick stats
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.calendar_month,
                    label: 'Este mes',
                    value: '$_thisMonthCount',
                    color: AppColors.primary,
                    subtitle: 'migrañas registradas',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: StatCard(
                    icon: Icons.celebration_outlined,
                    label: 'Días sin migraña',
                    value: _daysSinceLast != null ? '$_daysSinceLast' : '—',
                    color: AppColors.intensityLow,
                    subtitle: 'racha actual',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Last entry
          if (_lastEntry != null) ...[
            Row(
              children: [
                const Icon(Icons.access_time, size: 18, color: AppColors.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Última migraña registrada',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _LastEntryCard(entry: _lastEntry!),
          ],

          const SizedBox(height: AppSpacing.lg),

          // Quick add CTA
          _QuickAddCard(onTap: _addEntry),

          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

/// Card showing the last migraine entry details on the dashboard.
class _LastEntryCard extends StatelessWidget {
  final MigraineEntry entry;

  const _LastEntryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE d MMMM, yyyy', 'es');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: entry.intensity.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: Icon(
                  entry.intensity.icon,
                  color: entry.intensity.color,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateFormat.format(entry.date),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: entry.intensity.color.withValues(alpha: 0.12),
                            borderRadius:
                                BorderRadius.circular(AppRadius.extraLarge),
                          ),
                          child: Text(
                            'Intensidad ${entry.intensity.label}',
                            style: TextStyle(
                              color: entry.intensity.color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (entry.durationHours != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${entry.durationHours!.toStringAsFixed(entry.durationHours! % 1 == 0 ? 0 : 1)}h',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (entry.triggers.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: entry.triggers.map((t) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.extraLarge),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Triggers.iconFor(t),
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        t,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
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
    );
  }
}

/// Quick-add call-to-action card on the dashboard.
class _QuickAddCard extends StatelessWidget {
  final VoidCallback onTap;

  const _QuickAddCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¿Tienes migraña?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Toca para registrar una nueva entrada',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white70,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
