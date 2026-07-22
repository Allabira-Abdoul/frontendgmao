import '../../../core/state/view_state.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/theme.dart';
import '../../../../core/widgets/data_table_card.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../adapters/driving/state/user_notifier.dart';
import '../domain/models/user_profile.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  late final UserNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<UserNotifier>();
    _notifier.addListener(_onChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_notifier.state == ViewState.initial) {
        _notifier.fetchAll();
      }
    });
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _notifier.removeListener(_onChanged);
    super.dispose();
  }

  void _showUserForm([UserProfile? user]) {
    showDialog(context: context, builder: (context) => _UserFormDialog(notifier: _notifier, user: user));
  }

  void _showRoleForm([Role? role]) {
    showDialog(context: context, builder: (context) => _RoleFormDialog(notifier: _notifier, role: role));
  }

  void _showTeamForm([Team? team]) {
    showDialog(context: context, builder: (context) => _TeamFormDialog(notifier: _notifier, team: team));
  }

  void _adminResetPassword(UserProfile user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Password'),
        content: Text('Are you sure you want to reset the password for ${user.fullName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final code = await _notifier.adminResetPassword(user.id);
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Password Reset Successful'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Please communicate this temporary code to the user:'),
                const SizedBox(height: 16),
                SelectableText(
                  code,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2),
                ),
                const SizedBox(height: 16),
                const Text('They will be prompted to change it on their next login.', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to reset: $e')));
      }
    }
  }

  void _confirmDeleteUser(UserProfile user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to permanently delete ${user.fullName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      try {
        await _notifier.deleteUser(user.id);
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _confirmDeleteRole(Role role) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Role'),
        content: Text('Are you sure you want to delete role ${role.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      try {
        await _notifier.deleteRole(role.id);
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _confirmDeleteTeam(Team team) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Team'),
        content: Text('Are you sure you want to delete team ${team.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      try {
        await _notifier.deleteTeam(team.id);
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          title: Text('Personnel & Access', style: theme.textTheme.headlineMedium),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Users'),
              Tab(text: 'Roles'),
              Tab(text: 'Teams'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildUsersTab(),
            _buildRolesTab(),
            _buildTeamsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersTab() {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: () => _showUserForm(),
                icon: const Icon(Icons.person_add, size: 18),
                label: const Text('Add User'),
              ),
            ),
          ),
          Expanded(
            child: DataTableCard(
              title: 'Personnel Directory',
              subtitle: 'Manage roles and teams for all staff members',
              isLoading: _notifier.state == ViewState.loading,
              errorMessage: _notifier.errorMessage,
              onRetry: _notifier.fetchAll,
        columns: const [
          DataColumn(label: Text('Full Name')),
          DataColumn(label: Text('E-mail')),
          DataColumn(label: Text('Role')),
          DataColumn(label: Text('Team')),
          DataColumn(label: Text('Statut')),
          DataColumn(label: Text('Actions')),
        ],
        rows: _notifier.users.map((user) {
          return DataRow(
            cells: [
              DataCell(
                Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppTheme.primaryGreen,
                      child: Text(user.fullName[0].toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.white)),
                    ),
                    const SizedBox(width: 8),
                    Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              DataCell(Text(user.email, style: const TextStyle(color: Colors.grey))),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(user.role?.name ?? 'Unknown', style: const TextStyle(color: Colors.blue, fontSize: 12)),
                )
              ),
              DataCell(Text(user.team?.name ?? '-')),
              DataCell(_buildStatusPill(user.status)),
              DataCell(
                Wrap(
                  spacing: 4,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                      tooltip: 'Edit User',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => _showUserForm(user),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.vpn_key, color: Colors.orange, size: 20),
                      tooltip: 'Reset Password',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => _adminResetPassword(user),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                      tooltip: 'Delete User',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => _confirmDeleteUser(user),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
            ),
          ),
        ],
      );
  }

  Widget _buildRolesTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: () => _showRoleForm(),
              icon: const Icon(Icons.security, size: 18),
              label: const Text('Create Role'),
            ),
          ),
        ),
        Expanded(
          child: DataTableCard(
            title: 'System Roles',
            subtitle: 'Manage RBAC capabilities',
            isLoading: _notifier.state == ViewState.loading,
            errorMessage: _notifier.errorMessage,
            onRetry: _notifier.fetchAll,
            columns: const [
              DataColumn(label: Text('Role Name')),
              DataColumn(label: Text('Description')),
              DataColumn(label: Text('Privileges Count')),
              DataColumn(label: Text('Actions')),
            ],
            rows: _notifier.roles.map((role) {
              return DataRow(
                cells: [
                  DataCell(Text(role.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(role.description)),
                  DataCell(Text('${role.privileges.length} privileges')),
                  DataCell(
                    Wrap(
                      spacing: 4,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                          tooltip: 'Edit Role',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => _showRoleForm(role),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                          tooltip: 'Delete Role',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => _confirmDeleteRole(role),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTeamsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: () => _showTeamForm(),
              icon: const Icon(Icons.group_add, size: 18),
              label: const Text('Create Team'),
            ),
          ),
        ),
        Expanded(
          child: DataTableCard(
            title: 'Teams',
            subtitle: 'Manage operational groups',
            isLoading: _notifier.state == ViewState.loading,
            errorMessage: _notifier.errorMessage,
            onRetry: _notifier.fetchAll,
            columns: const [
              DataColumn(label: Text('Team Name')),
              DataColumn(label: Text('Description')),
              DataColumn(label: Text('Actions')),
            ],
            rows: _notifier.teams.map((team) {
              return DataRow(
                cells: [
                  DataCell(Text(team.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(team.description)),
                  DataCell(
                    Wrap(
                      spacing: 4,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                          tooltip: 'Edit Team',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => _showTeamForm(team),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                          tooltip: 'Delete Team',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => _confirmDeleteTeam(team),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusPill(String status) {
    Color color;
    Color bgColor;

    if (status == 'ACTIVE') {
      color = AppTheme.statusOnline;
      bgColor = AppTheme.statusOnlineBg;
    } else {
      color = AppTheme.statusCritical;
      bgColor = AppTheme.statusCriticalBg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _UserFormDialog extends StatefulWidget {
  final UserNotifier notifier;
  final UserProfile? user;

  const _UserFormDialog({required this.notifier, this.user});

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String _email = '';
  String _fullName = '';
  String _password = '';
  late String _status;
  String? _roleId;
  String? _teamId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fullName = widget.user?.fullName ?? '';
    _email = widget.user?.email ?? '';
    _status = widget.user?.status ?? 'ACTIVE';
    _roleId = widget.user?.role?.id;
    _teamId = widget.user?.team?.id ?? '';
    
    if (_roleId == null && widget.notifier.compactRoles.isNotEmpty) {
      _roleId = widget.notifier.compactRoles.first.id;
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_roleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a role')));
      return;
    }
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      if (widget.user == null) {
        await widget.notifier.createUser(
          email: _email,
          fullName: _fullName,
          password: _password,
          roleId: _roleId!,
          teamId: _teamId,
        );
      } else {
        await widget.notifier.updateUser(
          widget.user!.id,
          fullName: _fullName,
          status: _status,
          roleId: _roleId,
          teamId: _teamId,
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
    return FormDialog(
      title: isEdit ? 'Edit User' : 'Create User',
      isLoading: _isLoading,
      onCancel: () => Navigator.pop(context),
      onSubmit: _submit,
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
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
              if (!isEdit) TextFormField(
                decoration: const InputDecoration(labelText: 'Mot de passe'),
                obscureText: true,
                validator: (v) => v == null || v.length < 8 ? 'Min 8 chars' : null,
                onSaved: (v) => _password = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _email,
                decoration: const InputDecoration(labelText: 'Email Address'),
                enabled: !isEdit, // Email is typically not editable
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (!v.contains('@')) return 'Invalid email';
                  return null;
                },
                onSaved: (v) => _email = v!,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _roleId,
                decoration: const InputDecoration(labelText: 'Role'),
                items: widget.notifier.compactRoles.map((r) => DropdownMenuItem(value: r.id, child: Text(r.name))).toList(),
                onChanged: (v) => setState(() => _roleId = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                value: _teamId,
                decoration: const InputDecoration(labelText: 'Team (Optional)'),
                items: [
                  const DropdownMenuItem(value: '', child: Text('No Team')),
                  ...widget.notifier.compactTeams.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))),
                ],
                onChanged: (v) => setState(() => _teamId = v),
              ),
              if (isEdit) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  items: const [
                    DropdownMenuItem(value: 'ACTIVE', child: Text('Active')),
                    DropdownMenuItem(value: 'INACTIVE', child: Text('Inactive')),
                    DropdownMenuItem(value: 'LOCKED', child: Text('Locked')),
                  ],
                  onChanged: (v) => setState(() => _status = v!),
                  onSaved: (v) => _status = v!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleFormDialog extends StatefulWidget {
  final UserNotifier notifier;
  final Role? role;

  const _RoleFormDialog({required this.notifier, this.role});

  @override
  State<_RoleFormDialog> createState() => _RoleFormDialogState();
}

class _RoleFormDialogState extends State<_RoleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _description;
  late List<String> _selectedPrivileges;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _name = widget.role?.name ?? '';
    _description = widget.role?.description ?? '';
    _selectedPrivileges = widget.role?.privileges.toList() ?? [];
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    
    setState(() => _isLoading = true);
    try {
      if (widget.role == null) {
        await widget.notifier.createRole(name: _name, description: _description, privileges: _selectedPrivileges);
      } else {
        await widget.notifier.updateRole(widget.role!.id, name: _name, description: _description, privileges: _selectedPrivileges);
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
    return FormDialog(
      title: widget.role == null ? 'Create Role' : 'Edit Role',
      isLoading: _isLoading,
      onCancel: () => Navigator.pop(context),
      onSubmit: _submit,
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 500,
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Role Name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _name = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(labelText: 'Description'),
                onSaved: (v) => _description = v ?? '',
              ),
              const SizedBox(height: 16),
              const Text('Privileges', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
                  child: ListView(
                    children: widget.notifier.systemPrivileges.map((priv) {
                      return CheckboxListTile(
                        title: Text(priv, style: const TextStyle(fontSize: 14)),
                        value: _selectedPrivileges.contains(priv),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedPrivileges.add(priv);
                            } else {
                              _selectedPrivileges.remove(priv);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamFormDialog extends StatefulWidget {
  final UserNotifier notifier;
  final Team? team;

  const _TeamFormDialog({required this.notifier, this.team});

  @override
  State<_TeamFormDialog> createState() => _TeamFormDialogState();
}

class _TeamFormDialogState extends State<_TeamFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _description;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _name = widget.team?.name ?? '';
    _description = widget.team?.description ?? '';
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    
    setState(() => _isLoading = true);
    try {
      if (widget.team == null) {
        await widget.notifier.createTeam(name: _name, description: _description);
      } else {
        await widget.notifier.updateTeam(widget.team!.id, name: _name, description: _description);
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
    return FormDialog(
      title: widget.team == null ? 'Create Team' : 'Edit Team',
      isLoading: _isLoading,
      onCancel: () => Navigator.pop(context),
      onSubmit: _submit,
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Team Name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _name = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(labelText: 'Description'),
                onSaved: (v) => _description = v ?? '',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
