import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    final current = auth.currentUser;
    final users = auth.allUsers;
    final scheme = Theme.of(context).colorScheme;

    if (current == null || !current.canManageUsers) {
      return Scaffold(
        appBar: AppBar(title: const Text('User & Role Management')),
        body: const Center(
          child: Text('Admin permissions required to manage users.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('User & Role Management')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Role-Based Permissions',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: scheme.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '• Admin: Full shelter, capacity, alert & user management\n'
                    '• Coordinator: Check-in/out, alerts & incident tracking\n'
                    '• Viewer: Read-only directory & safety resources',
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...users.map((user) {
            final isSelf = user.email == current.email;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name + (isSelf ? ' (You)' : ''),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                user.email,
                                style: TextStyle(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        if (!isSelf)
                          IconButton(
                            tooltip: 'Remove user',
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () {
                              setState(() => auth.deleteUser(user.email));
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<UserRole>(
                      initialValue: user.userRole,
                      decoration: const InputDecoration(
                        labelText: 'Assigned Role',
                      ),
                      items: UserRole.values
                          .map(
                            (r) => DropdownMenuItem(
                              value: r,
                              child: Text(r.name.toUpperCase()),
                            ),
                          )
                          .toList(),
                      onChanged: isSelf
                          ? null
                          : (newRole) {
                              if (newRole != null) {
                                setState(
                                  () => auth.updateUserRole(user.email, newRole),
                                );
                              }
                            },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
