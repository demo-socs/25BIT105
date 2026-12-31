import 'package:flutter/material.dart';
import '../../services/offline_safety_service.dart';
import '../../services/shelter_service.dart';

class OfflineSafetyScreen extends StatelessWidget {
  const OfflineSafetyScreen({super.key});

  String _formatSync(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} $h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        OfflineSafetyService.instance,
        ShelterService.instance,
      ]),
      builder: (context, _) {
        final offlineService = OfflineSafetyService.instance;
        final bundle = offlineService.bundle;
        final shelters = ShelterService.instance.shelters;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Offline Safety Vault'),
            actions: [
              IconButton(
                tooltip: 'Sync offline cache',
                onPressed: offlineService.isOfflineMode
                    ? null
                    : () {
                        offlineService.refreshCache();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Offline safety cache updated.'),
                          ),
                        );
                      },
                icon: const Icon(Icons.sync_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: offlineService.isOfflineMode
                    ? scheme.tertiaryContainer
                    : scheme.primaryContainer,
                child: SwitchListTile(
                  title: Text(
                    offlineService.isOfflineMode
                        ? 'Offline Mode Active'
                        : 'Offline Cache Ready',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Last synced: ${_formatSync(bundle.syncedAt)} • All essential safety data stored locally',
                  ),
                  value: offlineService.isOfflineMode,
                  onChanged: offlineService.toggleOfflineMode,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: const Text('Evacuation Muster Point'),
                      subtitle: Text(bundle.musterPoint),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.radio_rounded),
                      title: const Text('Radio Channels'),
                      subtitle: Text(bundle.radioChannels),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cached Emergency Numbers',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      ...bundle.emergencyNumbers.map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.phone_outlined,
                                size: 16,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(item)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Essential Safety Protocols',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      ...bundle.keyProtocols.map(
                        (p) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text('• $p'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cached Shelter Directory (${shelters.length})',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      ...shelters.map(
                        (s) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.name),
                          subtitle: Text('${s.address}, ${s.city} • ${s.phone}'),
                          trailing: Text('${s.availableBeds} open'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
