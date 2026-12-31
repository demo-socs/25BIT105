import 'package:flutter/material.dart';

class _EvacStep {
  final String title;
  final String subtitle;
  final String detail;
  final IconData icon;

  const _EvacStep({
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.icon,
  });
}

class EvacuationScreen extends StatefulWidget {
  const EvacuationScreen({super.key});

  @override
  State<EvacuationScreen> createState() => _EvacuationScreenState();
}

class _EvacuationScreenState extends State<EvacuationScreen> {
  int _currentStep = 0;
  final Set<int> _completedSteps = {};

  static const List<_EvacStep> _steps = [
    _EvacStep(
      title: 'Sound & Verify Alarm',
      subtitle: 'Alert all floors immediately',
      detail:
          'Trigger the main shelter alarm, announce the evacuation over the PA system, and confirm the nature of the hazard.',
      icon: Icons.campaign_rounded,
    ),
    _EvacStep(
      title: 'Grab Go-Bag & Roster',
      subtitle: 'Secure resident list & medical kits',
      detail:
          'Take the daily resident sign-in roster, trauma/medical bag, two-way radio, and master facility keys.',
      icon: Icons.medical_services_outlined,
    ),
    _EvacStep(
      title: 'Assist Vulnerable Residents',
      subtitle: 'Prioritize mobility & medical needs',
      detail:
          'Assign staff to guide wheelchair users, elderly residents, families with young children, and medical bay patients.',
      icon: Icons.accessible_forward_rounded,
    ),
    _EvacStep(
      title: 'Follow Marked Exit Routes',
      subtitle: 'Stay low, never use elevators',
      detail:
          'Use the nearest illuminated stairwell or ground-floor exit. Close doors behind you to slow smoke or hazard spread.',
      icon: Icons.exit_to_app_rounded,
    ),
    _EvacStep(
      title: 'Assemble at Muster Point',
      subtitle: 'North Courtyard / Zone A',
      detail:
          'Keep all residents at least 50 meters clear of the building and emergency vehicle access lanes.',
      icon: Icons.groups_rounded,
    ),
    _EvacStep(
      title: 'Complete Roll Call',
      subtitle: 'Verify headcount & report status',
      detail:
          'Check off every resident and staff member against the roster. Report missing persons to emergency responders immediately.',
      icon: Icons.fact_check_rounded,
    ),
  ];

  void _markAndNext() {
    setState(() {
      _completedSteps.add(_currentStep);
      if (_currentStep < _steps.length - 1) {
        _currentStep++;
      }
    });
  }

  void _reset() {
    setState(() {
      _currentStep = 0;
      _completedSteps.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evacuation Safety Guide'),
        actions: [
          IconButton(
            tooltip: 'Reset steps',
            onPressed: _reset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: scheme.onErrorContainer,
                    size: 30,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Primary Muster Point: North Courtyard (Zone A)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: scheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_completedSteps.length} of ${_steps.length} evacuation steps verified',
                          style: TextStyle(color: scheme.onErrorContainer),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Stepper(
            physics: const NeverScrollableScrollPhysics(),
            currentStep: _currentStep,
            onStepTapped: (index) => setState(() => _currentStep = index),
            onStepContinue: _markAndNext,
            onStepCancel: _currentStep > 0
                ? () => setState(() => _currentStep--)
                : null,
            controlsBuilder: (context, details) {
              final isLast = _currentStep == _steps.length - 1;
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    FilledButton(
                      onPressed: details.onStepContinue,
                      child: Text(isLast ? 'Complete Guide' : 'Mark & Next'),
                    ),
                    if (_currentStep > 0) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: details.onStepCancel,
                        child: const Text('Back'),
                      ),
                    ],
                  ],
                ),
              );
            },
            steps: List.generate(_steps.length, (index) {
              final step = _steps[index];
              final isDone = _completedSteps.contains(index);
              return Step(
                isActive: index <= _currentStep || isDone,
                state: isDone
                    ? StepState.complete
                    : (index == _currentStep
                        ? StepState.editing
                        : StepState.indexed),
                title: Text(
                  step.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(step.subtitle),
                content: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(step.icon, color: scheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        step.detail,
                        style: const TextStyle(height: 1.45),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
