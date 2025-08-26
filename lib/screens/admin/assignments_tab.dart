import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'project_detail_screen.dart';

class AssignmentsTab extends StatefulWidget {
  final FirebaseFirestore firestore;
  final Future<void> Function(String, String) logNotification;

  const AssignmentsTab({
    super.key,
    required this.firestore,
    required this.logNotification,
  });

  @override
  State<AssignmentsTab> createState() => _AssignmentsTabState();
}

class _AssignmentsTabState extends State<AssignmentsTab>
    with AutomaticKeepAliveClientMixin {
  String? selectedProjectId;
  String? selectedManagerId;
  String? selectedClientId;
  bool _isAssigning = false;

  final Color primaryColor = const Color(0xFF265471);
  final Color accentColor = const Color(0xFF008080);

  @override
  bool get wantKeepAlive => true;

  Stream<List<QueryDocumentSnapshot>> _getProjectsStream() {
    return widget.firestore
        .collection('projects')
        .snapshots()
        .map((snap) => snap.docs);
  }

  Stream<List<QueryDocumentSnapshot>> _getUsersByRoleStream(String role) {
    return widget.firestore
        .collection('users')
        .where('role', isEqualTo: role)
        .snapshots()
        .map((snap) => snap.docs);
  }

  Future<void> _assignProject() async {
    if (selectedProjectId == null ||
        selectedManagerId == null ||
        selectedClientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select project, manager, and client')),
      );
      return;
    }

    setState(() => _isAssigning = true);

    try {
      final doc = await widget.firestore
          .collection('projects')
          .doc(selectedProjectId)
          .get();
      final projectData = doc.data() ?? {};
      final projectName = projectData['name'] ?? 'Unnamed Project';

      await widget.firestore
          .collection('projects')
          .doc(selectedProjectId)
          .update({
        'assignedManagerIds': FieldValue.arrayUnion([selectedManagerId]),
        'assignedClientIds': FieldValue.arrayUnion([selectedClientId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await widget.logNotification(
        'Project Assigned',
        'Project "$projectName" assigned to selected manager and client.',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project assigned successfully')),
        );

        setState(() {
          selectedProjectId = null;
          selectedManagerId = null;
          selectedClientId = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to assign project: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAssigning = false);
      }
    }
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required Stream<List<QueryDocumentSnapshot>> stream,
    required void Function(T?) onChanged,
    required String Function(Map<String, dynamic>) getDisplayText,
    required String Function(QueryDocumentSnapshot) getId,
  }) {
    return StreamBuilder<List<QueryDocumentSnapshot>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 56,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Container(
            height: 56,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(child: Text('Error: ${snapshot.error}')),
          );
        }

        final items = snapshot.data ?? [];

        if (items.isEmpty) {
          return Container(
            height: 56,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(child: Text('No ${label.toLowerCase()} found')),
          );
        }

        return DropdownButtonFormField<T>(
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          initialValue: value,
          onChanged: onChanged,
          items: items.map((doc) {
            final data = doc.data() as Map<String, dynamic>? ?? {};
            final displayText = getDisplayText(data);
            final id = getId(doc) as T;

            return DropdownMenuItem<T>(
              value: id,
              child: Text(displayText),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Assign Project to Team',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDropdown<String>(
                    label: 'Select Project',
                    value: selectedProjectId,
                    stream: _getProjectsStream(),
                    onChanged: (val) => setState(() => selectedProjectId = val),
                    getDisplayText: (data) => data['name'] ?? 'Unnamed Project',
                    getId: (doc) => doc.id,
                  ),
                  const SizedBox(height: 16),
                  _buildDropdown<String>(
                    label: 'Select Manager',
                    value: selectedManagerId,
                    stream: _getUsersByRoleStream('manager'),
                    onChanged: (val) => setState(() => selectedManagerId = val),
                    getDisplayText: (data) =>
                        data['displayName'] ?? 'Unnamed Manager',
                    getId: (doc) => doc.id,
                  ),
                  const SizedBox(height: 16),
                  _buildDropdown<String>(
                    label: 'Select Client',
                    value: selectedClientId,
                    stream: _getUsersByRoleStream('client'),
                    onChanged: (val) => setState(() => selectedClientId = val),
                    getDisplayText: (data) =>
                        data['displayName'] ?? 'Unnamed Client',
                    getId: (doc) => doc.id,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (selectedProjectId != null &&
                              selectedManagerId != null &&
                              selectedClientId != null &&
                              !_isAssigning)
                          ? _assignProject
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isAssigning
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Assign Project',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (selectedProjectId != null) ...[
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Selection',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    StreamBuilder<DocumentSnapshot>(
                      stream: widget.firestore
                          .collection('projects')
                          .doc(selectedProjectId)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox.shrink();

                        final data =
                            snapshot.data!.data() as Map<String, dynamic>? ??
                                {};
                        final projectName = data['name'] ?? 'Unknown Project';

                        return ListTile(
                          leading: const Icon(Icons.work, color: Colors.blue),
                          title: Text(projectName),
                          subtitle: const Text('Selected Project'),
                          trailing: IconButton(
                            icon: const Icon(Icons.info),
                            onPressed: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => ProjectDetailScreen(
                                    projectId: selectedProjectId!),
                              ));
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
