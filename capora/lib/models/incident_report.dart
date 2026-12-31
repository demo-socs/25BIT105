enum IncidentSeverity { low, medium, high, critical }

enum IncidentStatus { open, investigating, resolved }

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
  });

  IncidentReport copyWith({IncidentStatus? status}) {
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
    );
  }
}
