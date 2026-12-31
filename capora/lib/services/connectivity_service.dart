import 'dart:io';
import 'package:flutter/foundation.dart';

enum NetworkState { unknown, online, offline }

class ConnectivityService extends ChangeNotifier {
  ConnectivityService._internal();
  static final ConnectivityService instance = ConnectivityService._internal();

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
    try {
      final result = await InternetAddress.lookup('example.com')
          .timeout(const Duration(seconds: 4));
      connected = result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      connected = false;
    }

    _state = connected ? NetworkState.online : NetworkState.offline;
    _lastChecked = DateTime.now();
    _isChecking = false;
    notifyListeners();
    return connected;
  }
}
