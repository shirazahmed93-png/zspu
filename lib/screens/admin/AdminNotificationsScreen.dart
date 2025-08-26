import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  State<AdminNotificationsScreen> createState() =>
      _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  List<String> _targetUsers = ['all']; // Default to all users

  bool _isSending = false;

  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');
  final CollectionReference notificationsCollection =
      FirebaseFirestore.instance.collection('notifications');

  List<Map<String, String>> _allUsers = []; // {id, name}

  final Color primaryColor = const Color(0xFF265471);
  final Color accentColor = const Color(0xFF008080);

  @override
  void initState() {
    super.initState();
    _loadAllUsers();
  }

  Future<void> _loadAllUsers() async {
    try {
      final snapshot =
          await usersCollection.where('role', isEqualTo: 'manager').get();
      setState(() {
        _allUsers = snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  'name': (doc['displayName'] ?? 'Unnamed').toString(),
                })
            .toList();
      });
    } catch (e) {
      // Optional: handle load error
      print('Failed to load users: $e');
    }
  }

  void _toggleUserSelection(String userId) {
    setState(() {
      if (_targetUsers.contains('all')) {
        _targetUsers = [userId];
      } else {
        if (_targetUsers.contains(userId)) {
          _targetUsers.remove(userId);
          if (_targetUsers.isEmpty) {
            _targetUsers = ['all'];
          }
        } else {
          _targetUsers.add(userId);
        }
      }
    });
  }

  Future<void> _sendNotification() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSending = true;
    });

    try {
      await notificationsCollection.add({
        'title': _titleController.text.trim(),
        'content': _contentController.text.trim(),
        'targetUsers': _targetUsers,
        'readBy': [],
        'createdAt': FieldValue.serverTimestamp(),
      });

      _titleController.clear();
      _contentController.clear();
      setState(() {
        _targetUsers = ['all'];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification sent!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send notification: $e')),
      );
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  Widget _buildUserCheckboxes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          title: const Text("All Managers"),
          value: _targetUsers.contains('all'),
          onChanged: (val) {
            setState(() {
              if (val == true) {
                _targetUsers = ['all'];
              } else {
                _targetUsers = [];
              }
            });
          },
        ),
        const Divider(),
        if (_allUsers.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('No managers found',
                style: TextStyle(fontStyle: FontStyle.italic)),
          )
        else
          ..._allUsers.map((user) {
            final selected = _targetUsers.contains(user['id']);
            return CheckboxListTile(
              title: Text(user['name'] ?? ''),
              value: selected,
              onChanged: _targetUsers.contains('all')
                  ? null
                  : (_) => _toggleUserSelection(user['id']!),
            );
          }),
      ],
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin Notifications")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (val) =>
                        (val == null || val.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contentController,
                    decoration: const InputDecoration(labelText: 'Content'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  _buildUserCheckboxes(),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _isSending ? null : _sendNotification,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      backgroundColor: accentColor,
                    ),
                    child: _isSending
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child:
                                CircularProgressIndicator(color: Colors.white),
                          )
                        : const Text("Send Notification"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(top: 16, bottom: 8),
                child: Text(
                  "Recent Notifications",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            StreamBuilder<QuerySnapshot>(
              stream: notificationsCollection
                  .orderBy('createdAt', descending: true)
                  .limit(20)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text('Failed to load notifications');
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Text("No notifications sent yet.");
                }
                return ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final title = data['title'] ?? 'No Title';
                    final content = data['content'] ?? '';
                    final timestamp = data['createdAt'] as Timestamp?;
                    final dateStr = timestamp != null
                        ? "${timestamp.toDate().month}/${timestamp.toDate().day}/${timestamp.toDate().year}"
                        : '';
                    return ListTile(
                      title: Text(title),
                      subtitle: content.isNotEmpty ? Text(content) : null,
                      trailing: dateStr.isNotEmpty
                          ? Text(
                              dateStr,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            )
                          : null,
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
