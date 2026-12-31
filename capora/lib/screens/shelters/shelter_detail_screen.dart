import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/shelter.dart';
import '../../services/auth_service.dart';
import '../../services/shelter_service.dart';

class ShelterDetailScreen extends StatelessWidget {
  final Shelter shelter;

  const ShelterDetailScreen({super.key, required this.shelter});

  void _copyValue(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied: $value')),
    );
  }

  Future<void> _handleCheckAction(
    BuildContext context,
    Shelter current, {
    required bool isCheckIn,
  }) async {
    final guestCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(isCheckIn ? 'Shelter Check-In' : 'Shelter Check-Out'),
        content: TextField(
          controller: guestCtrl,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Resident Name (optional)',
            hintText: isCheckIn ? 'Walk-in Resident' : 'Departing Resident',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(isCheckIn ? 'Confirm Check-In' : 'Confirm Check-Out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final service = ShelterService.instance;
      final ok = isCheckIn
          ? service.checkIn(current.id, guestName: guestCtrl.text)
          : service.checkOut(current.id, guestName: guestCtrl.text);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? (isCheckIn
                    ? 'Checked in to ${current.name}.'
                    : 'Checked out from ${current.name}.')
                : 'Unable to update occupancy.',
          ),
        ),
      );
    }
    guestCtrl.dispose();
  }

  Future<void> _showCapacitySheet(BuildContext context, Shelter current) async {
    var total = current.totalBeds;
    var occupied = current.occupiedBeds;
    var accepting = current.isAcceptingIntake;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final available = (total - occupied).clamp(0, total);
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Manage Shelter Capacity',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Capacity'),
                      Row(
                        children: [
                          IconButton.outlined(
                            onPressed: total > 1
                                ? () => setModalState(() {
                                      total--;
                                      if (occupied > total) occupied = total;
                                    })
                                : null,
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              '$total',
                              style: Theme.of(ctx).textTheme.titleMedium,
                            ),
                          ),
                          IconButton.outlined(
                            onPressed: () => setModalState(() => total++),
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Occupied Spaces'),
                      Row(
                        children: [
                          IconButton.outlined(
                            onPressed: occupied > 0
                                ? () => setModalState(() => occupied--)
                                : null,
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              '$occupied',
                              style: Theme.of(ctx).textTheme.titleMedium,
                            ),
                          ),
                          IconButton.outlined(
                            onPressed: occupied < total
                                ? () => setModalState(() => occupied++)
                                : null,
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Accepting Intake'),
                    subtitle: Text('$available spaces available'),
                    value: accepting && available > 0,
                    onChanged: available > 0
                        ? (val) => setModalState(() => accepting = val)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      ShelterService.instance.updateCapacity(
                        current.id,
                        totalBeds: total,
                        occupiedBeds: occupied,
                        isAcceptingIntake: accepting,
                      );
                      Navigator.of(sheetCtx).pop();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Shelter capacity updated.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Capacity'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: ShelterService.instance,
      builder: (context, _) {
        final current = ShelterService.instance.getById(shelter.id);
        final available = current.availableBeds;
        final user = AuthService.instance.currentUser;
        final canManage = user?.canManageShelters ?? false;
        final canCheck = user?.canCheckInOut ?? false;

        return Scaffold(
          appBar: AppBar(
            title: Text(current.name),
            actions: [
              if (canManage)
                IconButton(
                  tooltip: 'Manage Capacity',
                  onPressed: () => _showCapacitySheet(context, current),
                  icon: const Icon(Icons.tune_rounded),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(label: Text(current.type)),
                          Chip(
                            backgroundColor: current.isAcceptingIntake
                                ? Colors.teal.withAlpha(30)
                                : scheme.errorContainer,
                            label: Text(
                              current.isAcceptingIntake
                                  ? 'Accepting Intake'
                                  : 'Full Capacity',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: current.isAcceptingIntake
                                    ? Colors.teal
                                    : scheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _SpaceStat(
                              label: 'Total Capacity',
                              value: '${current.totalBeds}',
                              color: scheme.primary,
                            ),
                          ),
                          Expanded(
                            child: _SpaceStat(
                              label: 'Occupied Spaces',
                              value: '${current.occupiedBeds}',
                              color: scheme.secondary,
                            ),
                          ),
                          Expanded(
                            child: _SpaceStat(
                              label: 'Available Spaces',
                              value: '$available',
                              color: Colors.teal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: current.occupancyRate,
                          minHeight: 8,
                        ),
                      ),
                      if (canCheck) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: available > 0
                                    ? () => _handleCheckAction(
                                          context,
                                          current,
                                          isCheckIn: true,
                                        )
                                    : null,
                                icon: const Icon(Icons.login_rounded, size: 18),
                                label: const Text('Check In'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: current.occupiedBeds > 0
                                    ? () => _handleCheckAction(
                                          context,
                                          current,
                                          isCheckIn: false,
                                        )
                                    : null,
                                icon:
                                    const Icon(Icons.logout_rounded, size: 18),
                                label: const Text('Check Out'),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () =>
                                  _copyValue(context, 'Phone', current.phone),
                              icon: const Icon(Icons.phone_outlined, size: 18),
                              label: const Text('Copy Phone'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () => _copyValue(
                                context,
                                'Address',
                                '${current.address}, ${current.city}',
                              ),
                              icon: const Icon(
                                Icons.directions_outlined,
                                size: 18,
                              ),
                              label: const Text('Copy Address'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About & Eligibility',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    shelter.description,
                    style: const TextStyle(height: 1.45),
                  ),
                  const Divider(height: 24),
                  _InfoLine(label: 'Eligibility', value: shelter.eligibility),
                  const SizedBox(height: 8),
                  _InfoLine(
                    label: 'Check-In Policy',
                    value: shelter.checkInPolicy,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bed & Unit Breakdown',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 10),
                  ...shelter.unitBreakdown.entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(entry.key),
                          Text(
                            '${entry.value} beds',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Address'),
                  subtitle: Text('${shelter.address}, ${shelter.city}'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.access_time_rounded),
                  title: const Text('Operating Hours'),
                  subtitle: Text(shelter.hours),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Phone'),
                  subtitle: Text(shelter.phone),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email'),
                  subtitle: Text(shelter.email),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded),
                  title: const Text('Site Coordinator'),
                  subtitle: Text(shelter.coordinator),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Amenities & Services',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: shelter.amenities
                        .map((item) => Chip(label: Text(item)))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
        );
      },
    );
  }
}

class _SpaceStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SpaceStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _InfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 2),
        Text(value),
      ],
    );
  }
}
