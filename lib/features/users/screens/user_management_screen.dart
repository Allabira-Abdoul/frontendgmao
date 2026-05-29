import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/error_retry_widget.dart';
import '../../users/adapters/driving/state/user_notifier.dart';
import '../../users/domain/models/app_user.dart';
import '../../../main.dart' show sl;

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  late final UserNotifier _notifier;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _roleFilter = 'All Roles';
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _notifier = sl<UserNotifier>();
    _notifier.addListener(_onNotifierChanged);
    if (_notifier.status == UserStatus.initial) {
      _notifier.loadUsers();
    }
  }

  void _onNotifierChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _notifier.removeListener(_onNotifierChanged);
    _searchController.dispose();
    super.dispose();
  }

  List<AppUser> get _filteredUsers {
    return _notifier.users.where((u) {
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          u.fullName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);
      final matchRole =
          _roleFilter == 'All Roles' || (u.role?.name == _roleFilter);
      return matchSearch && matchRole;
    }).toList();
  }

  List<String> get _roleOptions {
    final roles = {'All Roles'};
    for (final u in _notifier.users) {
      if (u.role != null) roles.add(u.role!.name);
    }
    return roles.toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'User Management',
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage system access, roles, and teams across the facility.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showUserFormDialog(context),
                    icon: const Icon(Icons.person_add_outlined, size: 18),
                    label: const Text('Add New User'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Filter row
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Search + filters
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (v) =>
                                  setState(() => _searchQuery = v),
                              decoration: const InputDecoration(
                                hintText: 'Search by name, email...',
                                prefixIcon: Icon(Icons.search, size: 20),
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          _FilterDropdown(
                            value: _roleFilter,
                            items: _roleOptions,
                            onChanged: (v) =>
                                setState(() => _roleFilter = v ?? 'All Roles'),
                            icon: Icons.badge_outlined,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Table
                      _buildTable(context, isDesktop),

                      const SizedBox(height: 12),

                      // Pagination
                      _buildPagination(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTable(BuildContext context, bool isDesktop) {
    if (_notifier.status == UserStatus.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryOrange),
        )),
      );
    }
    if (_notifier.status == UserStatus.error) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: ErrorRetryWidget(
          message: _notifier.error,
          onRetry: () => _notifier.loadUsers(page: _page),
        ),
      );
    }

    final users = _filteredUsers;
    if (users.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text('No users found.', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              Theme.of(context).brightness == Brightness.light
                  ? const Color(0xFFF9FAFB)
                  : const Color(0xFF1E293B),
            ),
            columnSpacing: 20,
            columns: const [
              DataColumn(label: Text('USER', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5))),
              DataColumn(label: Text('CONTACT', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5))),
              DataColumn(label: Text('STATUS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5))),
              DataColumn(label: Text('ROLE', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5))),
              DataColumn(label: Text('TEAM', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5))),
              DataColumn(label: Text('ACTIONS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5))),
            ],
            rows: users.map((user) => _buildUserRow(context, user)).toList(),
          ),
        ),
      );
    });
  }

  DataRow _buildUserRow(BuildContext context, AppUser user) {
    return DataRow(
      cells: [
        // USER column: avatar + name
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.primaryOrange.withValues(alpha: 0.15),
                child: Text(
                  user.fullName.isNotEmpty
                      ? user.fullName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                      color: AppTheme.primaryOrange,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  user.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        // CONTACT
        DataCell(Text(user.email,
            style: const TextStyle(fontSize: 13),
            overflow: TextOverflow.ellipsis)),
        // STATUS
        DataCell(_StatusBadge(status: user.status)),
        // ROLE
        DataCell(Text(user.role?.name ?? '—',
            style: const TextStyle(fontSize: 13),
            overflow: TextOverflow.ellipsis)),
        // TEAM
        DataCell(Text(user.teamName ?? '—',
            style: const TextStyle(fontSize: 13),
            overflow: TextOverflow.ellipsis)),
        // ACTIONS
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                tooltip: 'Edit',
                onPressed: () => _showUserFormDialog(context, user: user),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 18, color: AppTheme.statusCritical),
                tooltip: 'Delete',
                onPressed: () => _confirmDelete(context, user),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPagination(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          'Showing ${_notifier.users.length} users',
          style: theme.textTheme.bodyMedium,
        ),
        const Spacer(),
        _PageButton(
          icon: Icons.chevron_left,
          enabled: _page > 1,
          onTap: () {
            setState(() => _page--);
            _notifier.loadUsers(page: _page);
          },
        ),
        const SizedBox(width: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.primaryOrange,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text('$_page',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 4),
        _PageButton(
          icon: Icons.chevron_right,
          enabled: _notifier.users.length >= 20,
          onTap: () {
            setState(() => _page++);
            _notifier.loadUsers(page: _page);
          },
        ),
      ],
    );
  }

  void _showUserFormDialog(BuildContext context, {AppUser? user}) {
    showDialog(
      context: context,
      builder: (ctx) => _UserFormDialog(notifier: _notifier, user: user),
    );
  }

  void _confirmDelete(BuildContext context, AppUser user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete ${user.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusCritical),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await _notifier.deleteUser(user.id);
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable sub-widgets ─────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        bg = AppTheme.statusOnlineBg;
        fg = AppTheme.statusOnline;
        break;
      case 'INACTIVE':
        bg = const Color(0xFFF3F4F6);
        fg = Colors.grey;
        break;
      case 'LOCKED':
        bg = AppTheme.statusCriticalBg;
        fg = AppTheme.statusCritical;
        break;
      default:
        bg = const Color(0xFFF3F4F6);
        fg = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: fg),
          const SizedBox(width: 5),
          Text(
            status[0] + status.substring(1).toLowerCase(),
            style: TextStyle(
                color: fg, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final IconData icon;

  const _FilterDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD1D5DB)),
        borderRadius: BorderRadius.circular(8),
        color: theme.colorScheme.surface,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13))))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _PageButton(
      {required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          border: Border.all(
              color: enabled ? const Color(0xFFD1D5DB) : Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon,
            size: 18, color: enabled ? null : Colors.grey.shade400),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: AppTheme.statusCritical, size: 40),
            const SizedBox(height: 8),
            Text('Failed to load users', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 4),
            Text(message,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _UserFormDialog extends StatefulWidget {
  final AppUser? user;
  final UserNotifier notifier;

  const _UserFormDialog({this.user, required this.notifier});

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _fullName;
  late String _email;
  late String _password;
  late String _roleId;
  late String _status;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fullName = widget.user?.fullName ?? '';
    _email = widget.user?.email ?? '';
    _password = '';
    _roleId = widget.user?.role?.id ?? '';
    _status = widget.user?.status ?? 'ACTIVE';
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    
    setState(() => _isLoading = true);
    try {
      if (widget.user == null) {
        await widget.notifier.addUser(
          fullName: _fullName,
          email: _email,
          password: _password,
          roleId: _roleId,
        );
      } else {
        await widget.notifier.editUser(
          widget.user!.id,
          fullName: _fullName,
          email: _email,
          status: _status,
          roleId: _roleId.isNotEmpty ? _roleId : null,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.user != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit User' : 'Add New User'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _fullName,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _fullName = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _email,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _email = v!,
              ),
              if (!isEdit) const SizedBox(height: 12),
              if (!isEdit) TextFormField(
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (v) => v == null || v.length < 8 ? 'Min 8 chars' : null,
                onSaved: (v) => _password = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _roleId,
                decoration: const InputDecoration(labelText: 'Role ID (UUID)'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _roleId = v!,
              ),
              if (isEdit) const SizedBox(height: 12),
              if (isEdit) DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'ACTIVE', child: Text('Active')),
                  DropdownMenuItem(value: 'INACTIVE', child: Text('Inactive')),
                  DropdownMenuItem(value: 'LOCKED', child: Text('Locked')),
                ],
                onChanged: (v) => setState(() => _status = v!),
                onSaved: (v) => _status = v!,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            child: _isLoading 
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) 
                : Text(isEdit ? 'Save Changes' : 'Create User')),
      ],
    );
  }
}
