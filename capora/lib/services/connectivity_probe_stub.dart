Future<bool> probeNetworkConnectivity(List<String> hosts) async {
  // On web platforms, browsers manage connectivity and raw DNS lookups are unavailable.
  return true;
}
