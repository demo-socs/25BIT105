import 'package:flutter/material.dart';

class _PrepItem {
  final String id;
  final String title;
  final String category;
  bool isChecked;

  _PrepItem({
    required this.id,
    required this.title,
    required this.category,
    this.isChecked = false,
  });
}

class PreparednessScreen extends StatefulWidget {
  const PreparednessScreen({super.key});

  @override
  State<PreparednessScreen> createState() => _PreparednessScreenState();
}

class _PreparednessScreenState extends State<PreparednessScreen> {
  final List<_PrepItem> _items = [
    _PrepItem(
      id: 'p1',
      title: 'Verify 72-hour drinking water reserve',
      category: 'Water & Food',
      isChecked: true,
    ),
    _PrepItem(
      id: 'p2',
      title: 'Stock non-perishable meal packs',
      category: 'Water & Food',
      isChecked: true,
    ),
    _PrepItem(
      id: 'p3',
      title: 'Inspect trauma & first-aid kits',
      category: 'Medical & First Aid',
    ),
    _PrepItem(
      id: 'p4',
      title: 'Confirm prescription & allergy log',
      category: 'Medical & First Aid',
    ),
    _PrepItem(
      id: 'p5',
      title: 'Test backup generator & fuel level',
      category: 'Power & Comms',
      isChecked: true,
    ),
    _PrepItem(
      id: 'p6',
      title: 'Charge two-way radios & power banks',
      category: 'Power & Comms',
    ),
    _PrepItem(
      id: 'p7',
      title: 'Clear emergency exits & muster signs',
      category: 'Shelter & Safety',
    ),
    _PrepItem(
      id: 'p8',
      title: 'Prepare overflow cots & blankets',
      category: 'Shelter & Safety',
    ),
  ];

  Future<void> _addCustomItem() async {
    final ctrl = TextEditingController();
    var category = 'Shelter & Safety';
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Checklist Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Item'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  'Water & Food',
                  'Medical & First Aid',
                  'Power & Comms',
                  'Shelter & Safety',
                ]
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => category = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final text = ctrl.text.trim();
                if (text.isEmpty) return;
                setState(() {
                  _items.add(
                    _PrepItem(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      title: text,
                      category: category,
                    ),
                  );
                });
                Navigator.of(dialogCtx).pop();
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }

  void _resetAll() {
    setState(() {
      for (final item in _items) {
        item.isChecked = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final doneCount = _items.where((i) => i.isChecked).length;
    final progress = _items.isEmpty ? 0.0 : doneCount / _items.length;
    final percent = (progress * 100).round();
    final categories = _items.map((i) => i.category).toSet().toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Preparedness'),
        actions: [
          IconButton(
            tooltip: 'Reset checklist',
            onPressed: _resetAll,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCustomItem,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Item'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Readiness Score',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: scheme.onPrimaryContainer,
                            ),
                      ),
                      Text(
                        '$percent%',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onPrimaryContainer,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: scheme.surface.withAlpha(110),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$doneCount of ${_items.length} preparedness checks complete',
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...categories.map((cat) {
            final catItems = _items.where((i) => i.category == cat).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    cat,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                        ),
                  ),
                ),
                Card(
                  child: Column(
                    children: catItems.map((item) {
                      return CheckboxListTile(
                        value: item.isChecked,
                        title: Text(
                          item.title,
                          style: TextStyle(
                            decoration: item.isChecked
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        onChanged: (val) {
                          setState(() => item.isChecked = val ?? false);
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            );
          }),
        ],
      ),
    );
  }
}
