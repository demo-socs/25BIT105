import 'package:flutter/foundation.dart';

class OfflineSafetyBundle {
  final DateTime syncedAt;
  final String musterPoint;
  final String radioChannels;
  final List<String> emergencyNumbers;
  final List<String> keyProtocols;

  const OfflineSafetyBundle({
    required this.syncedAt,
    required this.musterPoint,
    required this.radioChannels,
    required this.emergencyNumbers,
    required this.keyProtocols,
  });
}

class OfflineSafetyService extends ChangeNotifier {
  OfflineSafetyService._internal();
  static final OfflineSafetyService instance = OfflineSafetyService._internal();

  bool _isOfflineMode = false;
  OfflineSafetyBundle _bundle = OfflineSafetyBundle(
    syncedAt: DateTime.now(),
    musterPoint: 'North Courtyard (Zone A) • 50m clear of building',
    radioChannels: 'Ch 1: Ops • Ch 2: Emergency/Weather • Ch 3: Medical',
    emergencyNumbers: const [
      '911 — Police / Fire / EMS',
      '988 — Crisis & Behavioral Support',
      '+1 (555) 234-8900 — Capora Operations Dispatch',
      '+1 (555) 602-1194 — Medical Triage Nurse Line',
      '+1 (555) 418-7720 — Facilities & Utility Emergency',
    ],
    keyProtocols: const [
      'Fire: Rescue, Alarm, Confine smoke, Evacuate to Zone A.',
      'Medical: Check responsiveness, call 911, apply direct pressure.',
      'Power Outage: Verify generator, switch to Radio Ch 2.',
      'Headcount: Cross-check resident roster at muster point.',
    ],
  );

  bool get isOfflineMode => _isOfflineMode;
  OfflineSafetyBundle get bundle => _bundle;

  void toggleOfflineMode(bool value) {
    _isOfflineMode = value;
    notifyListeners();
  }

  void refreshCache() {
    _bundle = OfflineSafetyBundle(
      syncedAt: DateTime.now(),
      musterPoint: _bundle.musterPoint,
      radioChannels: _bundle.radioChannels,
      emergencyNumbers: _bundle.emergencyNumbers,
      keyProtocols: _bundle.keyProtocols,
    );
    notifyListeners();
  }
}
