enum IncidentSeverity { low, medium, high, critical }

enum IncidentStatus { open, investigating, resolved }

extension IncidentStatusLabel on IncidentStatus {
  String get displayLabel => name.toUpperCase();
}

class IncidentTimelineEntry {
  final IncidentStatus status;
  final String note;
  final DateTime timestamp;

  const IncidentTimelineEntry({
    required this.status,
    required this.note,
    required this.timestamp,
  });
}

class IncidentReport {
  final String id;
  final String title;
  final String shelterName;
  final String category;
  final IncidentSeverity severity;
  final IncidentStatus status;
  final String description;
  final String reportedBy;
  final DateTime reportedAt;
  final List<IncidentTimelineEntry> timeline;

  const IncidentReport({
    required this.id,
    required this.title,
    required this.shelterName,
    required this.category,
    required this.severity,
    this.status = IncidentStatus.open,
    required this.description,
    required this.reportedBy,
    required this.reportedAt,
    this.timeline = const [],
  });

  IncidentReport copyWith({
    IncidentStatus? status,
    List<IncidentTimelineEntry>? timeline,
  }) {
    return IncidentReport(
      id: id,
      title: title,
      shelterName: shelterName,
      category: category,
      severity: severity,
      status: status ?? this.status,
      description: description,
      reportedBy: reportedBy,
      reportedAt: reportedAt,
      timeline: timeline ?? this.timeline,
    );
  }
}
