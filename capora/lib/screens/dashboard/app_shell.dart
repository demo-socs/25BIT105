import 'package:flutter/material.dart';
import '../../models/capora_task.dart';
import '../../services/alert_service.dart';
import 'activity_screen.dart';
import '../safety/alerts_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import '../shelters/shelters_screen.dart';

class AppShell extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const AppShell({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  final List<CaporaTask> _tasks = [
    CaporaTask(
      id: '1',
      title: 'Initialize Capora Android build',
      category: 'Engineering',
      priority: CaporaPriority.high,
      isCompleted: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    CaporaTask(
      id: '2',
      title: 'Configure Material 3 theme tokens',
      category: 'Design',
      priority: CaporaPriority.medium,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    CaporaTask(
      id: '3',
      title: 'Verify offline-ready state management',
      category: 'QA',
      priority: CaporaPriority.low,
      createdAt: DateTime.now(),
    ),
  ];

  void _addTask(String title, String category, CaporaPriority priority) {
    setState(() {
      _tasks.insert(
        0,
        CaporaTask(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: title,
          category: category,
          priority: priority,
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  void _toggleTask(String id) {
    setState(() {
      final index = _tasks.indexWhere((task) => task.id == id);
      if (index != -1) {
        _tasks[index] = _tasks[index].copyWith(
          isCompleted: !_tasks[index].isCompleted,
        );
      }
    });
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks.removeWhere((task) => task.id == id);
    });
  }

  Future<void> _showCreateTaskSheet() async {
    final titleController = TextEditingController();
    String selectedCategory = 'General';
    CaporaPriority selectedPriority = CaporaPriority.medium;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'New Capora Item',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'What do you want to accomplish?',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: const ['General', 'Engineering', 'Design', 'QA']
                        .map(
                          (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => selectedCategory = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<CaporaPriority>(
                    segments: const [
                      ButtonSegment(
                        value: CaporaPriority.low,
                        label: Text('Low'),
                      ),
                      ButtonSegment(
                        value: CaporaPriority.medium,
                        label: Text('Medium'),
                      ),
                      ButtonSegment(
                        value: CaporaPriority.high,
                        label: Text('High'),
                      ),
                    ],
                    selected: {selectedPriority},
                    onSelectionChanged: (selection) {
                      setModalState(() => selectedPriority = selection.first);
                    },
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () {
                      final trimmed = titleController.text.trim();
                      if (trimmed.isEmpty) return;
                      _addTask(trimmed, selectedCategory, selectedPriority);
                      Navigator.of(sheetContext).pop();
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Item'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    titleController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        tasks: _tasks,
        onToggleTask: _toggleTask,
        onDeleteTask: _deleteTask,
      ),
      ExploreScreen(tasks: _tasks),
      const SheltersScreen(),
      ActivityScreen(tasks: _tasks),
      ProfileScreen(
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        totalTasks: _tasks.length,
        completedTasks: _tasks.where((t) => t.isCompleted).length,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Capora',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          ListenableBuilder(
            listenable: AlertService.instance,
            builder: (context, _) {
              final unread = AlertService.instance.unreadCount;
              return IconButton(
                tooltip: 'Alerts & Notifications',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AlertsScreen(),
                    ),
                  );
                },
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: screens),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _showCreateTaskSheet,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Item'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.home_work_outlined),
            selectedIcon: Icon(Icons.home_work_rounded),
            label: 'Shelters',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
