import 'package:flutter/material.dart';
import '../../models/capora_task.dart';
import '../../services/shelter_service.dart';
import '../safety/emergency_resources_screen.dart';
import '../safety/evacuation_screen.dart';
import '../safety/incidents_screen.dart';
import '../safety/offline_safety_screen.dart';
import '../safety/preparedness_screen.dart';

class HomeScreen extends StatelessWidget {
  final List<CaporaTask> tasks;
  final ValueChanged<String> onToggleTask;
  final ValueChanged<String> onDeleteTask;

  const HomeScreen({
    super.key,
    required this.tasks,
    required this.onToggleTask,
    required this.onDeleteTask,
  });

  static const int _staffOnDuty = 24;
  static const int _todayIntakes = 9;

  Color _priorityColor(CaporaPriority priority, ColorScheme scheme) {
    switch (priority) {
      case CaporaPriority.high:
        return scheme.error;
      case CaporaPriority.medium:
        return scheme.primary;
      case CaporaPriority.low:
        return scheme.tertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ShelterService.instance,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final completedCount = tasks.where((t) => t.isCompleted).length;
        final shelters = ShelterService.instance.shelters;
    final totalCapacity =
        shelters.fold<int>(0, (sum, s) => sum + s.totalBeds);
    final occupiedSpaces =
        shelters.fold<int>(0, (sum, s) => sum + s.occupiedBeds);
    final availableSpaces = (totalCapacity - occupiedSpaces).clamp(0, totalCapacity);
    final occupancyRate =
        totalCapacity == 0 ? 0.0 : occupiedSpaces / totalCapacity;
    final occupancyPercent = (occupancyRate * 100).round();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 680;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scheme.primary,
                    scheme.secondary,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Shelter Dashboard',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Live occupancy & capacity overview',
                            style: TextStyle(
                              color: Colors.white.withAlpha(220),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(38),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$occupancyPercent% Full',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: occupancyRate,
                      minHeight: 8,
                      backgroundColor: Colors.white.withAlpha(60),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Total: $totalCapacity • Occupied: $occupiedSpaces • Available: $availableSpaces',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withAlpha(235),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: isWide ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: isWide ? 1.4 : 1.55,
              children: [
                _KpiCard(
                  label: 'Total Capacity',
                  value: '$totalCapacity',
                  icon: Icons.apartment_rounded,
                  accent: scheme.primary,
                ),
                _KpiCard(
                  label: 'Occupied Spaces',
                  value: '$occupiedSpaces',
                  icon: Icons.bed_rounded,
                  accent: scheme.secondary,
                ),
                _KpiCard(
                  label: 'Available Spaces',
                  value: '$availableSpaces',
                  icon: Icons.event_available_rounded,
                  accent: Colors.teal,
                ),
                _KpiCard(
                  label: 'Staff On Duty',
                  value: '$_staffOnDuty',
                  icon: Icons.groups_rounded,
                  accent: scheme.tertiary,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.task_alt_rounded, color: scheme.primary),
                title: const Text('Operations Progress'),
                subtitle: Text('$_todayIntakes intakes today • $completedCount/${tasks.length} tasks done'),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unit & Resource Capacity',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 14),
                    const _CapacityRow(
                      label: 'Family Units',
                      used: 38,
                      total: 45,
                    ),
                    const SizedBox(height: 12),
                    const _CapacityRow(
                      label: 'Emergency Cots',
                      used: 62,
                      total: 75,
                    ),
                    const SizedBox(height: 12),
                    const _CapacityRow(
                      label: 'Medical Bays',
                      used: 14,
                      total: 20,
                    ),
                    const SizedBox(height: 12),
                    const _CapacityRow(
                      label: 'Daily Meal Packs',
                      used: 164,
                      total: 200,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.health_and_safety_rounded, color: scheme.primary),
                title: const Text('Emergency Preparedness Checklist'),
                subtitle: const Text('Review water, medical, power & safety readiness'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PreparednessScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(Icons.directions_run_rounded, color: scheme.error),
                title: const Text('Evacuation Safety Instructions'),
                subtitle: const Text('Step-by-step emergency evacuation & muster guide'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const EvacuationScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(Icons.report_problem_outlined, color: scheme.secondary),
                title: const Text('Incident Reporting'),
                subtitle: const Text('Submit & track validated safety incident reports'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const IncidentsScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.local_hospital_rounded, color: Colors.teal),
                title: const Text('Emergency Contacts & Resources'),
                subtitle: const Text('24/7 dispatch numbers, radio channels & safety guides'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const EmergencyResourcesScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(Icons.offline_pin_outlined, color: scheme.primary),
                title: const Text('Offline Safety Vault'),
                subtitle: const Text('Access cached emergency info without internet'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const OfflineSafetyScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Operations Checklist',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            if (tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text('No items yet. Tap "New Item" to add one.'),
                ),
              )
            else
              ...tasks.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: Checkbox(
                        value: task.isCompleted,
                        onChanged: (_) => onToggleTask(task.id),
                      ),
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      subtitle: Row(
                        children: [
                          Text(task.category),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _priorityColor(task.priority, scheme)
                                  .withAlpha(28),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              task.priority.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: _priorityColor(task.priority, scheme),
                              ),
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => onDeleteTask(task.id),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: accent, size: 22),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CapacityRow extends StatelessWidget {
  final String label;
  final int used;
  final int total;

  const _CapacityRow({
    required this.label,
    required this.used,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : used / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text('$used / $total'),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
          ),
        ),
      ],
    );
  }
}
