import 'package:flutter/foundation.dart';
import '../models/incident_report.dart';

class IncidentService extends ChangeNotifier {
  IncidentService._internal();
  static final IncidentService instance = IncidentService._internal();

  final List<IncidentReport> _reports = [
    IncidentReport(
      id: 'inc-1',
      title: 'West stairwell emergency light flickering',
      shelterName: 'Capora Central Haven',
      category: 'Facility Issue',
      severity: IncidentSeverity.medium,
      status: IncidentStatus.investigating,
      description:
          'Backup LED fixture on floor 2 stairwell flickered during evening check.',
      reportedBy: 'Elena Vance',
      reportedAt: DateTime.now().subtract(const Duration(hours: 3)),
      timeline: [
        IncidentTimelineEntry(
          status: IncidentStatus.open,
          note: 'Incident reported by Elena Vance.',
          timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        IncidentTimelineEntry(
          status: IncidentStatus.investigating,
          note: 'Maintenance team assigned to inspect ballast.',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
    ),
    IncidentReport(
      id: 'inc-2',
      title: 'Minor slip near dining hall entrance',
      shelterName: 'Harborview Family Shelter',
      category: 'Safety Hazard',
      severity: IncidentSeverity.high,
      status: IncidentStatus.open,
      description:
          'Wet floor mat near entrance caused a minor slip; no injury, mat replaced.',
      reportedBy: 'Marcus Lin',
      reportedAt: DateTime.now().subtract(const Duration(hours: 1)),
      timeline: [
        IncidentTimelineEntry(
          status: IncidentStatus.open,
          note: 'Incident reported by Marcus Lin.',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ],
    ),
  ];

  List<IncidentReport> get reports => List.unmodifiable(_reports);
  int get activeCount =>
      _reports.where((r) => r.status != IncidentStatus.resolved).length;

  void addReport({
    required String title,
    required String shelterName,
    required String category,
    required IncidentSeverity severity,
    required String description,
    required String reportedBy,
  }) {
    final now = DateTime.now();
    _reports.insert(
      0,
      IncidentReport(
        id: now.microsecondsSinceEpoch.toString(),
        title: title.trim(),
        shelterName: shelterName,
        category: category,
        severity: severity,
        description: description.trim(),
        reportedBy: reportedBy.trim(),
        reportedAt: now,
        timeline: [
          IncidentTimelineEntry(
            status: IncidentStatus.open,
            note: 'Incident reported by ${reportedBy.trim()}.',
            timestamp: now,
          ),
        ],
      ),
    );
    notifyListeners();
  }

  void advanceStatus(String id, {String? note}) {
    final index = _reports.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final current = _reports[index];
    final next = switch (current.status) {
      IncidentStatus.open => IncidentStatus.investigating,
      IncidentStatus.investigating => IncidentStatus.resolved,
      IncidentStatus.resolved => IncidentStatus.open,
    };
    final entry = IncidentTimelineEntry(
      status: next,
      note: (note != null && note.trim().isNotEmpty)
          ? note.trim()
          : 'Status updated to ${next.name}.',
      timestamp: DateTime.now(),
    );
    _reports[index] = current.copyWith(
      status: next,
      timeline: [...current.timeline, entry],
    );
    notifyListeners();
  }
}
