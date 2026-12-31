import 'dart:io';
import 'package:flutter/foundation.dart';

enum NetworkState { unknown, online, offline }

class ConnectivityService extends ChangeNotifier {
  ConnectivityService._internal();
  static final ConnectivityService instance = ConnectivityService._internal();

  static const List<String> _probeHosts = ['dns.google', 'example.com'];

  NetworkState _state = NetworkState.unknown;
  DateTime? _lastChecked;
  bool _isChecking = false;

  NetworkState get state => _state;
  DateTime? get lastChecked => _lastChecked;
  bool get isChecking => _isChecking;

  Future<bool> checkConnectivity() async {
    _isChecking = true;
    notifyListeners();

    var connected = false;
    for (final host in _probeHosts) {
      try {
        final result = await InternetAddress.lookup(host)
            .timeout(const Duration(seconds: 3));
        if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
          connected = true;
          break;
        }
      } catch (_) {
        // Try next probe host for carrier/firewall resilience.
      }
    }

    _state = connected ? NetworkState.online : NetworkState.offline;
    _lastChecked = DateTime.now();
    _isChecking = false;
    notifyListeners();
    return connected;
  }
}
