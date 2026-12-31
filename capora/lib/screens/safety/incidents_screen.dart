import 'package:flutter/material.dart';
import '../../models/incident_report.dart';
import '../../services/auth_service.dart';
import '../../services/incident_service.dart';
import '../../services/shelter_service.dart';
import 'incident_history_screen.dart';

class IncidentsScreen extends StatefulWidget {
  const IncidentsScreen({super.key});

  @override
  State<IncidentsScreen> createState() => _IncidentsScreenState();
}

class _IncidentsScreenState extends State<IncidentsScreen> {
  IncidentStatus? _statusFilter;

  Color _severityColor(IncidentSeverity severity, ColorScheme scheme) {
    switch (severity) {
      case IncidentSeverity.critical:
      case IncidentSeverity.high:
        return scheme.error;
      case IncidentSeverity.medium:
        return Colors.orange;
      case IncidentSeverity.low:
        return scheme.primary;
    }
  }

  Future<void> _showReportForm() async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final reporterCtrl = TextEditingController(
      text: AuthService.instance.currentUser?.name ?? '',
    );

    final shelterNames =
        ShelterService.instance.shelters.map((s) => s.name).toList();
    String selectedShelter = shelterNames.first;
    String selectedCategory = 'Safety Hazard';
    IncidentSeverity selectedSeverity = IncidentSeverity.medium;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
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
                        'Report Safety Incident',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Incident Title',
                          hintText: 'Brief summary of what happened',
                        ),
                        validator: (v) {
                          final text = v?.trim() ?? '';
                          if (text.length < 5) {
                            return 'Title must be at least 5 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedShelter,
                        decoration: const InputDecoration(labelText: 'Shelter'),
                        items: shelterNames
                            .map(
                              (name) => DropdownMenuItem(
                                value: name,
                                child: Text(name),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setModalState(() => selectedShelter = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                        ),
                        items: const [
                          'Safety Hazard',
                          'Medical',
                          'Facility Issue',
                          'Security',
                          'Other',
                        ]
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setModalState(() => selectedCategory = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<IncidentSeverity>(
                        initialValue: selectedSeverity,
                        decoration: const InputDecoration(
                          labelText: 'Severity',
                        ),
                        items: IncidentSeverity.values
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.name.toUpperCase()),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setModalState(() => selectedSeverity = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Detailed Description',
                          hintText: 'Include location, impact, and immediate action',
                        ),
                        validator: (v) {
                          final text = v?.trim() ?? '';
                          if (text.length < 15) {
                            return 'Description must be at least 15 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: reporterCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Reported By',
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Reporter name is required.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          IncidentService.instance.addReport(
                            title: titleCtrl.text,
                            shelterName: selectedShelter,
                            category: selectedCategory,
                            severity: selectedSeverity,
                            description: descCtrl.text,
                            reportedBy: reporterCtrl.text,
                          );
                          Navigator.of(sheetCtx).pop();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Incident report submitted.'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.send_rounded),
                        label: const Text('Submit Report'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    descCtrl.dispose();
    reporterCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: IncidentService.instance,
      builder: (context, _) {
        final service = IncidentService.instance;
        final reports = _statusFilter == null
            ? service.reports
            : service.reports.where((r) => r.status == _statusFilter).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Incident Reporting'),
            actions: [
              IconButton(
                tooltip: 'Incident History & Tracking',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const IncidentHistoryScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.history_rounded),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showReportForm,
            icon: const Icon(Icons.report_problem_outlined),
            label: const Text('Report Incident'),
          ),
          body: Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                    const SizedBox(width: 8),
                    ...IncidentStatus.values.map((st) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(st.name.toUpperCase()),
                          selected: _statusFilter == st,
                          onSelected: (_) => setState(() => _statusFilter = st),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              Expanded(
                child: reports.isEmpty
                    ? const Center(child: Text('No incident reports found.'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: reports.length,
                        itemBuilder: (context, index) {
                          final r = reports[index];
                          final sevColor = _severityColor(r.severity, scheme);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Chip(
                                        backgroundColor:
                                            sevColor.withAlpha(28),
                                        label: Text(
                                          r.severity.name.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: sevColor,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Chip(
                                        label: Text(r.status.name.toUpperCase()),
                                      ),
                                      const Spacer(),
                                      Text(
                                        r.category,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    r.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${r.shelterName} • By ${r.reportedBy}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(r.description),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: OutlinedButton(
                                      onPressed: () =>
                                          service.advanceStatus(r.id),
                                      child: const Text('Advance Status'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
