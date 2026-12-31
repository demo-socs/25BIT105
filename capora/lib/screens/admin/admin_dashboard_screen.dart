import 'package:flutter/material.dart';
import '../../models/incident_report.dart';
import '../../models/shelter.dart';
import '../../services/alert_service.dart';
import '../../services/incident_service.dart';
import '../../services/shelter_service.dart';
import '../shelters/shelter_detail_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _showAddShelterSheet(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final coordCtrl = TextEditingController();
    final bedsCtrl = TextEditingController(text: '40');
    String selectedType = 'Emergency';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Add New Shelter',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Shelter Name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(labelText: 'Shelter Type'),
                    items: const ['Emergency', 'Family', 'Medical', 'Youth']
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => selectedType = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(labelText: 'Street Address'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: cityCtrl,
                    decoration: const InputDecoration(labelText: 'District / City'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Contact Phone'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: coordCtrl,
                    decoration: const InputDecoration(labelText: 'Coordinator'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: bedsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Total Capacity'),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n < 1) return 'Enter a number >= 1';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final beds = int.parse(bedsCtrl.text.trim());
                      final name = nameCtrl.text.trim();
                      ShelterService.instance.addShelter(
                        Shelter(
                          id: 'sh-${DateTime.now().microsecondsSinceEpoch}',
                          name: name,
                          type: selectedType,
                          description:
                              '$selectedType shelter managed through Capora Admin Console.',
                          eligibility: 'General intake per shelter guidelines.',
                          checkInPolicy: 'Walk-in & coordinator referral.',
                          address: addressCtrl.text.trim(),
                          city: cityCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          email: 'admin@capora.app',
                          hours: 'Open 24/7',
                          coordinator: coordCtrl.text.trim(),
                          totalBeds: beds,
                          occupiedBeds: 0,
                          isAcceptingIntake: true,
                          amenities: const ['24/7 Intake', 'Hot Meals', 'Wi-Fi'],
                          unitBreakdown: {'Standard Beds': beds},
                        ),
                      );
                      Navigator.of(sheetCtx).pop();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added $name.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.add_business_rounded),
                    label: const Text('Create Shelter'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    addressCtrl.dispose();
    cityCtrl.dispose();
    phoneCtrl.dispose();
    coordCtrl.dispose();
    bedsCtrl.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, Shelter shelter) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Shelter'),
        content: Text('Remove "${shelter.name}" from the directory?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) {
      ShelterService.instance.removeShelter(shelter.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        ShelterService.instance,
        AlertService.instance,
        IncidentService.instance,
      ]),
      builder: (context, _) {
        final shelters = ShelterService.instance.shelters;
        final accepting = shelters.where((s) => s.isAcceptingIntake).length;
        final unreadAlerts = AlertService.instance.unreadCount;
        final openIncidents = IncidentService.instance.reports
            .where((r) => r.status != IncidentStatus.resolved)
            .length;

        return Scaffold(
          appBar: AppBar(title: const Text('Admin Shelter Console')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddShelterSheet(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Shelter'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.9,
                children: [
                  _AdminStat(
                    label: 'Total Shelters',
                    value: '${shelters.length}',
                    color: scheme.primary,
                  ),
                  _AdminStat(
                    label: 'Accepting Intake',
                    value: '$accepting',
                    color: Colors.teal,
                  ),
                  _AdminStat(
                    label: 'Unread Alerts',
                    value: '$unreadAlerts',
                    color: Colors.orange,
                  ),
                  _AdminStat(
                    label: 'Active Incidents',
                    value: '$openIncidents',
                    color: scheme.error,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Manage Shelters',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...shelters.map(
                (shelter) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                shelter.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Switch(
                              value: shelter.isAcceptingIntake,
                              onChanged: shelter.availableBeds > 0 ||
                                      shelter.isAcceptingIntake
                                  ? (_) => ShelterService.instance
                                      .toggleIntake(shelter.id)
                                  : null,
                            ),
                          ],
                        ),
                        Text(
                          '${shelter.type} • ${shelter.city} • ${shelter.occupiedBeds}/${shelter.totalBeds} occupied',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => _confirmDelete(context, shelter),
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text('Remove'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.tonal(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        ShelterDetailScreen(shelter: shelter),
                                  ),
                                );
                              },
                              child: const Text('Manage'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AdminStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _AdminStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
