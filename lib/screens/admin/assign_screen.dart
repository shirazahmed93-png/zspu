import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'project_detail_screen.dart';

class AssignScreen extends StatefulWidget {
  const AssignScreen({super.key});

  @override
  State<AssignScreen> createState() => _AssignScreenState();
}

class _AssignScreenState extends State<AssignScreen>
    with AutomaticKeepAliveClientMixin {
  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');
  final CollectionReference projectsCollection =
      FirebaseFirestore.instance.collection('projects');

  final Map<String, String?> _selectedProjectForUser = {};
  final Map<String, String> _selectedRoleForUser = {};

  bool _isAdmin = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _verifyAdmin();
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> _verifyAdmin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Not logged in, handle accordingly
      setState(() {
        _isAdmin = false;
        _loading = false;
      });
      return;
    }

    try {
      final idTokenResult = await user.getIdTokenResult(true);
      final claims = idTokenResult.claims;
      print('Admin claims: $claims');
      if (mounted) {
        setState(() {
          _isAdmin = claims != null && claims['admin'] == true;
          _loading = false;
        });
      }
    } catch (e) {
      print('Failed to get id token: $e');
      if (mounted) {
        setState(() {
          _isAdmin = false;
          _loading = false;
        });
      }
    }
  }

  Future<void> _approveUser(String userId, String role) async {
    try {
      await usersCollection.doc(userId).update({
        'approved': true,
        'role': role,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User approved and assigned role.')),
        );
      }
    } catch (e) {
      print('Error approving user: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to approve user: $e')),
        );
      }
    }
  }

  Future<void> _rejectUser(String userId) async {
    try {
      await usersCollection.doc(userId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User rejected and removed.')),
        );
      }
    } catch (e) {
      print('Error rejecting user: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to reject user: $e')),
        );
      }
    }
  }

  Future<void> _assignProject(String userId) async {
    final selectedProject = _selectedProjectForUser[userId];
    if (selectedProject == null) return;

    try {
      final userDocRef = usersCollection.doc(userId);
      final snapshot = await userDocRef.get();
      final data = snapshot.data() as Map<String, dynamic>?;
      final currentProjects =
          List<String>.from(data?['assignedProjects'] ?? []);

      if (!currentProjects.contains(selectedProject)) {
        currentProjects.add(selectedProject);
        await userDocRef.update({
          'assignedProjects': currentProjects,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Project assigned successfully')),
          );
        }
      }
    } catch (e) {
      print('Error assigning project: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to assign project: $e')),
        );
      }
    }
  }

  void _showAssignProjectDialog(
      String userId, List<dynamic> currentProjects) async {
    final projectsSnapshot = await projectsCollection.get();
    final availableProjects = projectsSnapshot.docs
        .where((doc) => !currentProjects.contains(doc.id))
        .toList();

    String? selectedProject = _selectedProjectForUser[userId];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Assign Project'),
              content: DropdownButtonFormField<String>(
                initialValue: selectedProject,
                hint: const Text('Select a project'),
                items: availableProjects
                    .map((doc) => DropdownMenuItem(
                          value: doc.id,
                          child: Text(doc.get('name') ?? 'Unnamed project'),
                        ))
                    .toList(),
                onChanged: (val) => setDialogState(() => selectedProject = val),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    if (selectedProject != null) {
                      setState(() =>
                          _selectedProjectForUser[userId] = selectedProject);
                      _assignProject(userId).then((_) {
                        Navigator.pop(context);
                      });
                    }
                  },
                  child: const Text('Assign'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_isAdmin) {
      return const Center(child: Text('Access denied. Admins only.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pending User Approvals',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream:
                usersCollection.where('approved', isEqualTo: false).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(
                    child: Text('Error loading data: ${snapshot.error}'));
              }

              final docs = snapshot.data?.docs ?? [];

              if (docs.isEmpty) {
                return Card(
                  color: Colors.pink.shade50,
                  child: const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('No pending approvals'),
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final userId = doc.id;
                  final userData = doc.data() as Map<String, dynamic>? ?? {};
                  final assignedProjects =
                      List<String>.from(userData['assignedProjects'] ?? []);

                  _selectedRoleForUser.putIfAbsent(userId, () {
                    final role = userData['role'];
                    if (role is String &&
                        (role == 'client' || role == 'manager')) {
                      return role;
                    }
                    return 'client';
                  });

                  return Card(
                    color: Colors.pink.shade50,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: StatefulBuilder(
                        builder: (context, setLocalState) {
                          String role = _selectedRoleForUser[userId]!;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.orange,
                                    child: Text(
                                      (userData['displayName'] ?? 'U')
                                          .toString()
                                          .substring(0, 1)
                                          .toUpperCase(),
                                      style:
                                          const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          userData['displayName'] ?? 'No Name',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16),
                                        ),
                                        Text(userData['email'] ?? 'No Email'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                initialValue: role,
                                decoration: const InputDecoration(
                                  labelText: 'Assign Role',
                                  border: OutlineInputBorder(),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                      value: 'client', child: Text('Client')),
                                  DropdownMenuItem(
                                      value: 'manager', child: Text('Manager')),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setLocalState(() => role = val);
                                    setState(() =>
                                        _selectedRoleForUser[userId] = val);
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.work_outline),
                                label: const Text('Assign Project'),
                                onPressed: () => _showAssignProjectDialog(
                                    userId, assignedProjects),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.check,
                                          color: Colors.white),
                                      label: const Text('Approve'),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green),
                                      onPressed: () => _approveUser(userId,
                                          _selectedRoleForUser[userId]!),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.close,
                                          color: Colors.white),
                                      label: const Text('Reject'),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red),
                                      onPressed: () => _rejectUser(userId),
                                    ),
                                  ),
                                ],
                              ),
                              if (assignedProjects.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                const Text('Assigned Projects:',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                ...assignedProjects.map((pid) {
                                  return StreamBuilder<DocumentSnapshot>(
                                    stream:
                                        projectsCollection.doc(pid).snapshots(),
                                    builder: (context, projSnap) {
                                      if (!projSnap.hasData ||
                                          !projSnap.data!.exists) {
                                        return const SizedBox.shrink();
                                      }
                                      final projData = projSnap.data!.data()
                                          as Map<String, dynamic>?;

                                      return ListTile(
                                        title: Text(
                                            projData?['name'] ?? 'No name'),
                                        subtitle: Text(
                                            'Status: ${projData?['status'] ?? "Unknown"}'),
                                        trailing: const Icon(
                                            Icons.arrow_forward_ios,
                                            size: 16),
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ProjectDetailScreen(
                                                      projectId: pid),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  );
                                }),
                              ]
                            ],
                          );
                        },
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
