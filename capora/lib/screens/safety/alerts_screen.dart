import 'package:flutter/material.dart';
import '../../models/emergency_alert.dart';
import '../../services/alert_service.dart';
import '../../services/auth_service.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  AlertSeverity? _filter;

  Color _severityColor(AlertSeverity severity, ColorScheme scheme) {
    switch (severity) {
      case AlertSeverity.critical:
        return scheme.error;
      case AlertSeverity.warning:
        return Colors.orange;
      case AlertSeverity.info:
        return scheme.primary;
    }
  }

  String _formatAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Future<void> _showBroadcastDialog() async {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    final shelterCtrl = TextEditingController(text: 'All Shelters');
    var severity = AlertSeverity.warning;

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Broadcast Emergency Alert',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Alert Title'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: shelterCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Target Shelter / Area',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: msgCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Alert Message',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<AlertSeverity>(
                    segments: const [
                      ButtonSegment(
                        value: AlertSeverity.info,
                        label: Text('Info'),
                      ),
                      ButtonSegment(
                        value: AlertSeverity.warning,
                        label: Text('Warning'),
                      ),
                      ButtonSegment(
                        value: AlertSeverity.critical,
                        label: Text('Critical'),
                      ),
                    ],
                    selected: {severity},
                    onSelectionChanged: (sel) {
                      setModalState(() => severity = sel.first);
                    },
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty ||
                          msgCtrl.text.trim().isEmpty) {
                        return;
                      }
                      AlertService.instance.broadcastAlert(
                        title: titleCtrl.text,
                        message: msgCtrl.text,
                        shelterName: shelterCtrl.text,
                        severity: severity,
                      );
                      Navigator.of(sheetCtx).pop();
                    },
                    icon: const Icon(Icons.campaign_rounded),
                    label: const Text('Send Alert'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    msgCtrl.dispose();
    shelterCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: AlertService.instance,
      builder: (context, _) {
        final service = AlertService.instance;
        final alerts = _filter == null
            ? service.alerts
            : service.alerts.where((a) => a.severity == _filter).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Alerts & Notifications'),
            actions: [
              if (service.unreadCount > 0)
                TextButton(
                  onPressed: service.markAllRead,
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          floatingActionButton:
              (AuthService.instance.currentUser?.canBroadcastAlerts ?? false)
                  ? FloatingActionButton.extended(
                      onPressed: _showBroadcastDialog,
                      icon: const Icon(Icons.campaign_rounded),
                      label: const Text('Broadcast'),
                    )
                  : null,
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
                      selected: _filter == null,
                      onSelected: (_) => setState(() => _filter = null),
                    ),
                    const SizedBox(width: 8),
                    ...AlertSeverity.values.map((sev) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(sev.name.toUpperCase()),
                          selected: _filter == sev,
                          onSelected: (_) => setState(() => _filter = sev),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              Expanded(
                child: alerts.isEmpty
                    ? const Center(child: Text('No alerts in this category.'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: alerts.length,
                        itemBuilder: (context, index) {
                          final alert = alerts[index];
                          final color = _severityColor(alert.severity, scheme);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => service.markAsRead(alert.id),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: color.withAlpha(28),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            alert.severity.name.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: color,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        if (!alert.isRead)
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: scheme.primary,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        const Spacer(),
                                        Text(
                                          _formatAgo(alert.timestamp),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      alert.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      alert.shelterName,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: scheme.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(alert.message),
                                    const SizedBox(height: 10),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: alert.isAcknowledged
                                          ? Chip(
                                              avatar: const Icon(
                                                Icons.check_rounded,
                                                size: 16,
                                              ),
                                              label: const Text('Acknowledged'),
                                            )
                                          : OutlinedButton(
                                              onPressed: () =>
                                                  service.acknowledge(alert.id),
                                              child: const Text('Acknowledge'),
                                            ),
                                    ),
                                  ],
                                ),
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
