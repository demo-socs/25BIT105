import 'package:flutter_test/flutter_test.dart';
import 'package:capora/models/emergency_alert.dart';
import 'package:capora/models/incident_report.dart';
import 'package:capora/services/alert_service.dart';
import 'package:capora/services/incident_service.dart';

void main() {
  test('AlertService broadcasts and acknowledges alerts', () {
    final alerts = AlertService.instance;
    final initialCount = alerts.alerts.length;

    alerts.broadcastAlert(
      title: 'Test Surge Alert',
      message: 'Prepare overflow cots.',
      shelterName: 'Capora Central Haven',
      severity: AlertSeverity.warning,
    );
    expect(alerts.alerts.length, initialCount + 1);

    final created = alerts.alerts.first;
    alerts.acknowledge(created.id);
    expect(alerts.alerts.first.isAcknowledged, isTrue);
  });

  test('IncidentService adds and advances incident reports', () {
    final incidents = IncidentService.instance;
    final initialCount = incidents.reports.length;

    incidents.addReport(
      title: 'Door latch check',
      shelterName: 'Capora Central Haven',
      category: 'Facility Issue',
      severity: IncidentSeverity.low,
      description: 'Side exit latch inspected and lubricated.',
      reportedBy: 'Elena Vance',
    );
    expect(incidents.reports.length, initialCount + 1);

    final report = incidents.reports.first;
    incidents.advanceStatus(report.id, note: 'Assigned to maintenance');
    expect(incidents.reports.first.status, IncidentStatus.investigating);
  });
}
