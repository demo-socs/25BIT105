import 'package:flutter/foundation.dart';
import '../models/emergency_alert.dart';

class AlertService extends ChangeNotifier {
  AlertService._internal();
  static final AlertService instance = AlertService._internal();

  final List<EmergencyAlert> _alerts = [
    EmergencyAlert(
      id: 'al-1',
      title: 'Near Capacity Warning',
      message: 'Only 2 medical respite beds remain open. Route non-medical intake to Capora Central Haven.',
      shelterName: 'St. Jude Medical Respite',
      severity: AlertSeverity.critical,
      timestamp: DateTime.now().subtract(const Duration(minutes: 18)),
    ),
    EmergencyAlert(
      id: 'al-2',
      title: 'Cold Weather Surge Protocol',
      message: 'Overnight temperatures dropping below freezing. Activate overflow emergency cots by 18:00.',
      shelterName: 'All Metro Shelters',
      severity: AlertSeverity.warning,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    EmergencyAlert(
      id: 'al-3',
      title: 'Evening Meal Delivery Confirmed',
      message: '200 hot meal packs scheduled for arrival at 17:30.',
      shelterName: 'Capora Central Haven',
      severity: AlertSeverity.info,
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      isRead: true,
    ),
  ];

  List<EmergencyAlert> get alerts => List.unmodifiable(_alerts);
  int get unreadCount => _alerts.where((a) => !a.isRead).length;
  List<EmergencyAlert> get unreadAlerts =>
      _alerts.where((a) => !a.isRead).toList();

  void broadcastAlert({
    required String title,
    required String message,
    required String shelterName,
    required AlertSeverity severity,
  }) {
    _alerts.insert(
      0,
      EmergencyAlert(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        message: message.trim(),
        shelterName: shelterName.trim().isEmpty
            ? 'All Shelters'
            : shelterName.trim(),
        severity: severity,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _alerts.indexWhere((a) => a.id == id);
    if (index != -1 && !_alerts[index].isRead) {
      _alerts[index] = _alerts[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void acknowledge(String id) {
    final index = _alerts.indexWhere((a) => a.id == id);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(
        isRead: true,
        isAcknowledged: true,
      );
      notifyListeners();
    }
  }

  void markAllRead() {
    for (var i = 0; i < _alerts.length; i++) {
      _alerts[i] = _alerts[i].copyWith(isRead: true);
    }
    notifyListeners();
  }
}
