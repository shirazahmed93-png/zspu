import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:zspu/widgets/brand_app_bar.dart';

import 'project_detail_screen.dart';
import 'create_project_dialog.dart';
import 'recycle_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  final String projectId;

  const ProjectDetailScreen({required this.projectId, super.key});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();

  final _nameCtl = TextEditingController();
  final _descCtl = TextEditingController();
  final _addressCtl = TextEditingController();

  String? _status;

  List<String> _assignedClientIds = [];
  List<String> _assignedManagerIds = [];

  final _projects = FirebaseFirestore.instance.collection('projects');
  final _users = FirebaseFirestore.instance.collection('users');
  final _recycleBin = FirebaseFirestore.instance.collection('recycle_bin');

  bool _loading = true;
  bool _saving = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _loadProject();
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _descCtl.dispose();
    _addressCtl.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> _loadProject() async {
    try {
      final snap = await _projects.doc(widget.projectId).get();
      if (!snap.exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Project data not found')));
          Navigator.pop(context);
        }
        return;
      }
      final data = snap.data() ?? {};

      _nameCtl.text = data['name'] ?? '';
      _descCtl.text = data['description'] ?? '';
      _addressCtl.text = data['address'] ?? '';

      final statusValue = data['status']?.toString().toLowerCase();
      switch (statusValue) {
        case 'not started':
          _status = 'Not Started';
          break;
        case 'active':
          _status = 'Active';
          break;
        case 'completed':
          _status = 'Completed';
          break;
        case 'on hold':
          _status = 'On Hold';
          break;
        default:
          _status = null;
      }

      _assignedClientIds = List<String>.from(data['assignedClientIds'] ?? []);
      _assignedManagerIds = List<String>.from(data['assignedManagerIds'] ?? []);

      if (mounted) setState(() => _loading = false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to load project: $e')));
        Navigator.pop(context);
      }
    }
  }

  Future<void> _saveProject() async {
    if (!_formKey.currentState!.validate()) return;
    if (_status == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select project status')));
      return;
    }
    setState(() => _saving = true);
    try {
      await _projects.doc(widget.projectId).update({
        'name': _nameCtl.text.trim(),
        'description': _descCtl.text.trim(),
        'address': _addressCtl.text.trim(),
        'status': _status,
        'assignedClientIds': _assignedClientIds,
        'assignedManagerIds': _assignedManagerIds,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Project updated successfully')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update project: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteProject() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Project'),
        content: const Text(
            'Are you sure you want to delete this project? It will be moved to recycle bin for 30 days.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _deleting = true);
    try {
      final snap = await _projects.doc(widget.projectId).get();
      if (!snap.exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Project data not found')));
          setState(() => _deleting = false);
        }
        return;
      }
      final projectData = snap.data()!;
      projectData['deletedAt'] = FieldValue.serverTimestamp();

      await _recycleBin.doc(widget.projectId).set(projectData);
      await _projects.doc(widget.projectId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Project moved to recycle bin')));
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const RecycleBinScreen()));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete project: $e')));
        setState(() => _deleting = false);
      }
    }
  }

  Widget _buildMultiSelectChips(String label, List<String> selectedIds,
      void Function(String, bool) onChanged, String role) {
    return StreamBuilder<QuerySnapshot>(
      stream: _users.where('role', isEqualTo: role).snapshots(),
      builder: (ctx, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final users = snapshot.data!.docs;

        if (users.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text("$label: No users found.",
                style: const TextStyle(fontStyle: FontStyle.italic)),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: users.map((user) {
                final data = user.data() as Map<String, dynamic>;
                final id = user.id;
                final name = data['displayName'] ?? 'Unnamed';
                final isSelected = selectedIds.contains(id);
                return FilterChip(
                  label: Text(name),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        selectedIds.add(id);
                      } else {
                        selectedIds.remove(id);
                      }
                    });
                    onChanged(id, selected);
                  },
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // for AutomaticKeepAliveClientMixin
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return HeroMode(
      enabled: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Project Detail'),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleting ? null : _deleteProject,
              color: Colors.redAccent,
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  TextFormField(
                    controller: _nameCtl,
                    decoration:
                        const InputDecoration(labelText: 'Project Name'),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descCtl,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressCtl,
                    decoration: const InputDecoration(labelText: 'Address'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(
                          value: 'Not Started', child: Text('Not Started')),
                      DropdownMenuItem(value: 'Active', child: Text('Active')),
                      DropdownMenuItem(
                          value: 'Completed', child: Text('Completed')),
                      DropdownMenuItem(
                          value: 'On Hold', child: Text('On Hold')),
                    ],
                    onChanged: (val) => setState(() => _status = val),
                    validator: (val) => val == null ? 'Select Status' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildMultiSelectChips('Assign Clients', _assignedClientIds,
                      (id, selected) {
                    if (selected) {
                      _assignedClientIds.add(id);
                    } else {
                      _assignedClientIds.remove(id);
                    }
                  }, 'client'),
                  const SizedBox(height: 12),
                  _buildMultiSelectChips('Assign Managers', _assignedManagerIds,
                      (id, selected) {
                    if (selected) {
                      _assignedManagerIds.add(id);
                    } else {
                      _assignedManagerIds.remove(id);
                    }
                  }, 'manager'),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saving ? null : _saveProject,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14)),
                          child: _saving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Save'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _deleting ? null : _deleteProject,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14)),
                          child: _deleting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Delete'),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
