import 'package:flutter/material.dart';
import '../../models/capora_task.dart';

class ExploreScreen extends StatefulWidget {
  final List<CaporaTask> tasks;

  const ExploreScreen({super.key, required this.tasks});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final categories = ['All', 'General', 'Engineering', 'Design', 'QA'];
    final filtered = _selectedCategory == 'All'
        ? widget.tasks
        : widget.tasks.where((t) => t.category == _selectedCategory).toList();

    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              return FilterChip(
                label: Text(category),
                selected: _selectedCategory == category,
                onSelected: (_) {
                  setState(() => _selectedCategory = category);
                },
              );
            },
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No items in this category.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: Icon(
                          item.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                        ),
                        title: Text(item.title),
                        subtitle: Text('${item.category} • ${item.priority.name}'),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
