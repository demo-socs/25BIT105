import 'dart:io';

Future<bool> probeNetworkConnectivity(List<String> hosts) async {
  for (final host in hosts) {
    try {
      final result =
          await InternetAddress.lookup(host).timeout(const Duration(seconds: 3));
      if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
        return true;
      }
    } catch (_) {
      // Try next probe host for carrier/firewall resilience.
    }
  }
  return false;
}
