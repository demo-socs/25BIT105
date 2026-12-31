import 'package:flutter/foundation.dart';
import 'connectivity_probe_stub.dart'
    if (dart.library.io) 'connectivity_probe_io.dart';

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

    final connected = await probeNetworkConnectivity(_probeHosts);

    _state = connected ? NetworkState.online : NetworkState.offline;
    _lastChecked = DateTime.now();
    _isChecking = false;
    notifyListeners();
    return connected;
  }
}
