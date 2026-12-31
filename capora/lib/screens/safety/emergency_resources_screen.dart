import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _EmergencyContact {
  final String name;
  final String role;
  final String phone;
  final String availability;
  final IconData icon;

  const _EmergencyContact({
    required this.name,
    required this.role,
    required this.phone,
    required this.availability,
    required this.icon,
  });
}

class _SafetyResource {
  final String title;
  final String summary;
  final List<String> steps;

  const _SafetyResource({
    required this.title,
    required this.summary,
    required this.steps,
  });
}

class EmergencyResourcesScreen extends StatelessWidget {
  const EmergencyResourcesScreen({super.key});

  static const List<_EmergencyContact> _contacts = [
    _EmergencyContact(
      name: 'Emergency Services (Police / Fire / EMS)',
      role: 'Immediate life-safety response',
      phone: '911',
      availability: '24/7 Immediate',
      icon: Icons.local_hospital_rounded,
    ),
    _EmergencyContact(
      name: 'Capora Operations Dispatch',
      role: 'Central shelter coordination & overflow',
      phone: '+1 (555) 234-8900',
      availability: '24/7 On-Call',
      icon: Icons.headset_mic_rounded,
    ),
    _EmergencyContact(
      name: 'Medical Triage Nurse Line',
      role: 'St. Jude Medical Respite clinical desk',
      phone: '+1 (555) 602-1194',
      availability: '24/7 Clinical',
      icon: Icons.medical_information_outlined,
    ),
    _EmergencyContact(
      name: 'Crisis & Behavioral Support',
      role: 'Mental health & de-escalation hotline',
      phone: '988',
      availability: '24/7 Confidential',
      icon: Icons.support_agent_rounded,
    ),
    _EmergencyContact(
      name: 'Facilities & Utility Emergency',
      role: 'Power, HVAC, water & generator support',
      phone: '+1 (555) 418-7720',
      availability: '24/7 Rapid',
      icon: Icons.build_circle_outlined,
    ),
  ];

  static const List<_SafetyResource> _resources = [
    _SafetyResource(
      title: 'First Aid & Medical Triage',
      summary: 'Immediate steps while waiting for EMS',
      steps: [
        'Ensure the area is safe before approaching the resident.',
        'Call 911 for unresponsiveness, chest pain, or severe bleeding.',
        'Apply firm direct pressure to bleeding wounds with sterile gauze.',
        'Document time, symptoms, and actions in Incident Reporting.',
      ],
    ),
    _SafetyResource(
      title: 'Fire & Smoke Response',
      summary: 'RACE protocol for shelter facilities',
      steps: [
        'Rescue anyone in immediate danger if safe to do so.',
        'Activate the nearest pull-station alarm and call 911.',
        'Confine smoke by closing doors behind you (do not lock).',
        'Evacuate via marked exits to North Courtyard (Zone A).',
      ],
    ),
    _SafetyResource(
      title: 'Severe Weather & Power Outage',
      summary: 'Shelter-in-place and backup power readiness',
      steps: [
        'Move residents away from exterior windows and glass doors.',
        'Verify emergency lighting and backup generator startup.',
        'Switch staff communication to Radio Channel 2.',
      ],
    ),
    _SafetyResource(
      title: 'De-escalation & Resident Safety',
      summary: 'Calm communication and space management',
      steps: [
        'Maintain a calm tone and respectful personal space.',
        'Involve a second staff member or site coordinator early.',
        'Offer a quiet space away from crowded common areas.',
      ],
    ),
  ];

  void _copyPhone(BuildContext context, _EmergencyContact contact) {
    Clipboard.setData(ClipboardData(text: contact.phone));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${contact.name}: ${contact.phone}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Contacts & Resources')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '24/7 Emergency Contacts',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          ..._contacts.map(
            (contact) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(
                    contact.icon,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                title: Text(
                  contact.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${contact.role}\n${contact.phone} • ${contact.availability}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: 'Copy number',
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () => _copyPhone(context, contact),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Safety Resources & Protocols',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          ..._resources.map(
            (resource) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                title: Text(
                  resource.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(resource.summary),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: resource.steps
                    .map(
                      (step) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '• ',
                              style: TextStyle(
                                color: scheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Expanded(child: Text(step)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.radio_rounded),
              title: Text('Shelter Radio Channels'),
              subtitle: Text(
                'Ch 1: General Ops • Ch 2: Emergency/Weather • Ch 3: Medical',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
