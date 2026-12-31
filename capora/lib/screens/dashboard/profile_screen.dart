import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/connectivity_service.dart';
import '../../services/database_service.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/auth_screen.dart';
import '../admin/user_management_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final int totalTasks;
  final int completedTasks;

  const ProfileScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.totalTasks,
    required this.completedTasks,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _showEditProfileSheet(AuthUser? user) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user?.name ?? '');
    final roleCtrl = TextEditingController(text: user?.role ?? 'Coordinator');
    final phoneCtrl = TextEditingController(text: user?.phone ?? '');
    final orgCtrl = TextEditingController(text: user?.organization ?? '');
    final bioCtrl = TextEditingController(text: user?.bio ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Edit Personal Information',
                    style: Theme.of(sheetCtx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Name is required'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: roleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Role / Title',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: orgCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Shelter / Organization',
                      prefixIcon: Icon(Icons.apartment_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: bioCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Bio',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final res = AuthService.instance.updateProfile(
                        name: nameCtrl.text,
                        role: roleCtrl.text,
                        phone: phoneCtrl.text,
                        organization: orgCtrl.text,
                        bio: bioCtrl.text,
                      );
                      Navigator.of(sheetCtx).pop();
                      if (mounted) {
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              res.success
                                  ? 'Profile updated.'
                                  : (res.error ?? 'Could not update profile.'),
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Changes'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    nameCtrl.dispose();
    roleCtrl.dispose();
    phoneCtrl.dispose();
    orgCtrl.dispose();
    bioCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final scheme = Theme.of(context).colorScheme;
    final initials = (user?.name.isNotEmpty ?? false)
        ? user!.name.trim().split(RegExp(r'\s+')).take(2).map((w) => w[0]).join().toUpperCase()
        : 'CU';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Capora User',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (user != null)
                        Text(
                          '${user.role} • ${user.email}',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.completedTasks} / ${widget.totalTasks} items completed',
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit profile',
                  onPressed: () => _showEditProfileSheet(user),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: const Text('Phone'),
                subtitle: Text(
                  (user?.phone.isNotEmpty ?? false) ? user!.phone : 'Not set',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.apartment_rounded),
                title: const Text('Organization'),
                subtitle: Text(
                  (user?.organization.isNotEmpty ?? false)
                      ? user!.organization
                      : 'Not set',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.notes_rounded),
                title: const Text('Bio'),
                subtitle: Text(
                  (user?.bio.isNotEmpty ?? false) ? user!.bio : 'Not set',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Switch between light and dark theme'),
            value: widget.isDarkMode,
            onChanged: (_) => widget.onToggleTheme(),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          child: ListTile(
            leading: Icon(Icons.android_rounded),
            title: Text('Android Compatibility'),
            subtitle: Text('com.capora.sheltermanagement • Android 5.0+ (API 21+)'),
          ),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: ConnectivityService.instance,
          builder: (context, _) {
            final net = ConnectivityService.instance;
            final statusText = switch (net.state) {
              NetworkState.online => 'Online (Wi-Fi / Cellular ready)',
              NetworkState.offline => 'Offline (Local Safety Vault active)',
              NetworkState.unknown => 'Tap to test mobile network reachability',
            };
            return Card(
              child: ListTile(
                leading: Icon(
                  net.state == NetworkState.offline
                      ? Icons.wifi_off_rounded
                      : Icons.network_check_rounded,
                ),
                title: const Text('Network Connectivity'),
                subtitle: Text(statusText),
                trailing: net.isChecking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : TextButton(
                        onPressed: net.checkConnectivity,
                        child: const Text('Check'),
                      ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: DatabaseService.instance,
          builder: (context, _) {
            final db = DatabaseService.instance;
            final syncText = switch (db.syncStatus) {
              SyncStatus.syncing => 'Synchronizing database...',
              SyncStatus.synced =>
                'Synced (${db.pendingChanges} pending changes)',
              SyncStatus.offline =>
                'Offline — ${db.pendingChanges} changes queued locally',
              SyncStatus.idle =>
                'Local DB ready • ${db.pendingChanges} pending sync',
            };
            return Card(
              child: ListTile(
                leading: const Icon(Icons.storage_rounded),
                title: const Text('Database & Sync'),
                subtitle: Text(syncText),
                trailing: TextButton(
                  onPressed: db.syncStatus == SyncStatus.syncing
                      ? null
                      : () async {
                          final ok = await db.synchronize();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'Database synchronized.'
                                      : 'Offline — changes kept safely in local DB.',
                                ),
                              ),
                            );
                          }
                        },
                  child: const Text('Sync Now'),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        if (user?.canManageShelters ?? false) ...[
          Card(
            child: ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: const Text('Admin Shelter Console'),
              subtitle: const Text('Add, edit, toggle intake & manage shelters'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AdminDashboardScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (user?.canManageUsers ?? false) ...[
          Card(
            child: ListTile(
              leading: const Icon(Icons.manage_accounts_outlined),
              title: const Text('User & Role Management'),
              subtitle: const Text('Manage team accounts & RBAC permissions'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const UserManagementScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        Card(
          child: ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Sign Out'),
            onTap: () {
              AuthService.instance.logout();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => AuthScreen(
                    onToggleTheme: widget.onToggleTheme,
                    isDarkMode: widget.isDarkMode,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
