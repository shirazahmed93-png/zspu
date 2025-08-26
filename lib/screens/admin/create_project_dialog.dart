import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CreateProjectDialog extends StatefulWidget {
  const CreateProjectDialog({super.key});

  @override
  State<CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<CreateProjectDialog> {
  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');
  final CollectionReference projectsCollection =
      FirebaseFirestore.instance.collection('projects');

  final TextEditingController _nameCtl = TextEditingController();
  final TextEditingController _descCtl = TextEditingController();
  final TextEditingController _addressCtl = TextEditingController();

  List<Map<String, dynamic>> _clients = [];
  List<Map<String, dynamic>> _managers = [];

  bool _isLoading = false;

  String? _selectedStatus;
  final List<String> _selectedClients = [];
  final List<String> _selectedManagers = [];

  final Color primaryColor = const Color(0xFF265471);
  final Color accentColor = const Color(0xFF008080);

  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _descCtl.dispose();
    _addressCtl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      final clientSnap =
          await usersCollection.where('role', isEqualTo: 'client').get();
      final managerSnap =
          await usersCollection.where('role', isEqualTo: 'manager').get();

      setState(() {
        _clients = clientSnap.docs
            .map((d) => {
                  'id': d.id,
                  'name': (d.data() as Map)['displayName'] ?? 'Unnamed',
                })
            .toList();
        _managers = managerSnap.docs
            .map((d) => {
                  'id': d.id,
                  'name': (d.data() as Map)['displayName'] ?? 'Unnamed',
                })
            .toList();
      });
    } catch (e) {
      // You may want to show error feedback here
      print('Failed loading users: $e');
    }
  }

  Future<void> _createProject() async {
    if (_nameCtl.text.trim().isEmpty) {
      _showError('Project Name is required.');
      return;
    }
    if (_selectedStatus == null) {
      _showError('Please select a status.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await projectsCollection.add({
        'name': _nameCtl.text.trim(),
        'description': _descCtl.text.trim(),
        'address': _addressCtl.text.trim(),
        'status': _selectedStatus!,
        'assignedClientIds': _selectedClients,
        'assignedManagerIds': _selectedManagers,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project created successfully!')),
        );
      }
    } catch (e) {
      _showError('Failed to create project: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  Widget _buildMultiSelectChips(String label, List<String> selectedIds,
      void Function(String, bool) onChanged, List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text('No $label found',
            style: const TextStyle(fontStyle: FontStyle.italic)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: items.map((item) {
            final id = item['id'] as String;
            final name = item['name'] as String;
            final selected = selectedIds.contains(id);
            return FilterChip(
              label: Text(name),
              selected: selected,
              onSelected: (bool selectedVal) {
                onChanged(id, selectedVal);
              },
              selectedColor: accentColor.withOpacity(0.3),
              checkmarkColor: accentColor,
              backgroundColor: Colors.grey[200],
              labelStyle: TextStyle(
                color: selected ? accentColor : Colors.black87,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _stepContent() {
    switch (_currentStep) {
      case 0:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Enter Project Name",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtl,
              decoration: const InputDecoration(
                  labelText: 'Project Name',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)))),
              autofocus: true,
            ),
          ],
        );
      case 1:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Enter Project Description",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtl,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)))),
            ),
          ],
        );
      case 2:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Enter Project Address",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _addressCtl,
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)))),
            ),
          ],
        );
      case 3:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Select Project Status",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12))),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
              initialValue: _selectedStatus,
              hint: const Text('Select Status'),
              validator: (value) =>
                  value == null ? 'Please select a status' : null,
              onChanged: (val) {
                setState(() {
                  _selectedStatus = val;
                });
              },
              items: const [
                DropdownMenuItem(
                    value: 'Not Started', child: Text('Not Started')),
                DropdownMenuItem(value: 'Active', child: Text('Active')),
                DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                DropdownMenuItem(value: 'On Hold', child: Text('On Hold')),
              ],
            ),
          ],
        );
      case 4:
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMultiSelectChips('Assign Clients', _selectedClients,
                  (id, selected) {
                setState(() {
                  if (selected) {
                    _selectedClients.add(id);
                  } else {
                    _selectedClients.remove(id);
                  }
                });
              }, _clients),
              const SizedBox(height: 20),
              _buildMultiSelectChips('Assign Managers', _selectedManagers,
                  (id, selected) {
                setState(() {
                  if (selected) {
                    _selectedManagers.add(id);
                  } else {
                    _selectedManagers.remove(id);
                  }
                });
              }, _managers),
            ],
          ),
        );
      default:
        return Container();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Image.asset('assets/logo.png',
              height: 32, width: 32, fit: BoxFit.contain),
          const SizedBox(width: 12),
          Text(
            _currentStep < 4
                ? 'Step ${_currentStep + 1} of 5'
                : 'Review & Submit',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: primaryColor,
            ),
          ),
        ],
      ),
      content: _stepContent(),
      actions: [
        if (_currentStep > 0)
          TextButton(
            onPressed: () {
              setState(() {
                _currentStep--;
              });
            },
            child: Text('Back',
                style:
                    TextStyle(color: accentColor, fontWeight: FontWeight.w600)),
          ),
        TextButton(
          onPressed: _isLoading
              ? null
              : () {
                  if (_currentStep == 0 && _nameCtl.text.trim().isEmpty) {
                    _showError('Project Name is required.');
                    return;
                  }
                  if (_currentStep == 3 && _selectedStatus == null) {
                    _showError('Please select a status.');
                    return;
                  }
                  if (_currentStep < 4) {
                    setState(() {
                      _currentStep++;
                    });
                  } else {
                    _createProject();
                  }
                },
          style: TextButton.styleFrom(
            backgroundColor: _isLoading ? Colors.grey : accentColor,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : Text(
                  _currentStep < 4 ? 'Next' : 'Submit',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
        ),
      ],
    );
  }
}
