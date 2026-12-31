enum AlertSeverity { info, warning, critical }

extension AlertSeverityLabel on AlertSeverity {
  String get displayLabel => name.toUpperCase();
}

class EmergencyAlert {
  final String id;
  final String title;
  final String message;
  final String shelterName;
  final AlertSeverity severity;
  final DateTime timestamp;
  final bool isRead;
  final bool isAcknowledged;

  const EmergencyAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.shelterName,
    required this.severity,
    required this.timestamp,
    this.isRead = false,
    this.isAcknowledged = false,
  });

  EmergencyAlert copyWith({
    bool? isRead,
    bool? isAcknowledged,
  }) {
    return EmergencyAlert(
      id: id,
      title: title,
      message: message,
      shelterName: shelterName,
      severity: severity,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      isAcknowledged: isAcknowledged ?? this.isAcknowledged,
    );
  }
}
