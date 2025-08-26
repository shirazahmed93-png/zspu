import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:zspu/widgets/brand_app_bar.dart';

import 'project_detail_screen.dart';

class ProjectAddScreen extends StatefulWidget {
  const ProjectAddScreen({super.key});

  @override
  State<ProjectAddScreen> createState() => _ProjectAddScreenState();
}

class _ProjectAddScreenState extends State<ProjectAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtl = TextEditingController();
  final _descCtl = TextEditingController();
  String? _status = 'Not Started';

  final List<String> _assignedClientIds = [];
  final List<String> _assignedManagerIds = [];

  final _projects = FirebaseFirestore.instance.collection('projects');
  final _users = FirebaseFirestore.instance.collection('users');

  bool _saving = false;

  @override
  void dispose() {
    _nameCtl.dispose();
    _descCtl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
    });

    try {
      await _projects.add({
        'name': _nameCtl.text.trim(),
        'description': _descCtl.text.trim(),
        'status': _status ?? 'Not Started',
        'assignedClientIds': _assignedClientIds,
        'assignedManagerIds': _assignedManagerIds,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project created successfully')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create project: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Widget _buildMultiSelectChips(String label, List<String> selectedIds,
      void Function(String id, bool selected) onChanged, String role) {
    return StreamBuilder<QuerySnapshot>(
      stream: _users.where('role', isEqualTo: role).snapshots(),
      builder: (context, snapshot) {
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
            child: Text('No $role users found for selection'),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: users.map((userDoc) {
                final id = userDoc.id;
                final data = userDoc.data() as Map<String, dynamic>? ?? {};
                final name = data['displayName'] ?? 'Unnamed';

                final isSelected = selectedIds.contains(id);

                return FilterChip(
                  label: Text(name),
                  selected: isSelected,
                  onSelected: (selected) {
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
    return Scaffold(
      appBar: const BrandAppBar(pageName: 'Add Project'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameCtl,
                  decoration: const InputDecoration(labelText: 'Project Name'),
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
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(
                        value: 'Not Started', child: Text('Not Started')),
                    DropdownMenuItem(value: 'Active', child: Text('Active')),
                    DropdownMenuItem(
                        value: 'Completed', child: Text('Completed')),
                    DropdownMenuItem(value: 'On Hold', child: Text('On Hold')),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _status = val;
                    });
                  },
                  validator: (val) =>
                      val == null ? 'Please select a status' : null,
                ),
                const SizedBox(height: 16),
                _buildMultiSelectChips(
                    'Assign Clients (optional)', _assignedClientIds,
                    (id, selected) {
                  setState(() {
                    if (selected) {
                      _assignedClientIds.add(id);
                    } else {
                      _assignedClientIds.remove(id);
                    }
                  });
                }, 'client'),
                const SizedBox(height: 16),
                _buildMultiSelectChips(
                    'Assign Managers (optional)', _assignedManagerIds,
                    (id, selected) {
                  setState(() {
                    if (selected) {
                      _assignedManagerIds.add(id);
                    } else {
                      _assignedManagerIds.remove(id);
                    }
                  });
                }, 'manager'),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 24),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Create Project',
                          style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
