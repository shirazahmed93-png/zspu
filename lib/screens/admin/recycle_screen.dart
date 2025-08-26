import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:zspu/widgets/brand_app_bar.dart';

class RecycleBinScreen extends StatefulWidget {
  const RecycleBinScreen({super.key});

  @override
  State<RecycleBinScreen> createState() => _RecycleBinScreenState();
}

class _RecycleBinScreenState extends State<RecycleBinScreen> {
  final CollectionReference recycleBinCollection =
      FirebaseFirestore.instance.collection('recycle_bin');

  String _processingId = ''; // tracking processing document id

  Future<void> _restoreProject(String docId, Map<String, dynamic> data) async {
    setState(() {
      _processingId = docId;
    });

    try {
      final projectsCollection =
          FirebaseFirestore.instance.collection('projects');

      final restoredData = Map<String, dynamic>.from(data);
      restoredData.remove('deletedAt'); // Remove deleted timestamp

      await projectsCollection.doc(docId).set(restoredData);
      await recycleBinCollection.doc(docId).delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project restored successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to restore project: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _processingId = '';
        });
      }
    }
  }

  Future<void> _deletePermanently(String docId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Permanently'),
        content: const Text(
            'This project will be permanently deleted and cannot be recovered. Proceed?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _processingId = docId;
      });

      try {
        await recycleBinCollection.doc(docId).delete();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Project permanently deleted')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting project: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _processingId = '';
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BrandAppBar(
        pageName: 'Recycle Bin',
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: recycleBinCollection
            .orderBy('deletedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('Recycle bin is empty.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final Map<String, dynamic> data =
                  doc.data() as Map<String, dynamic>;
              final name = data['name']?.toString() ?? 'Unnamed Project';
              final desc = data['description']?.toString() ?? '';
              final deletedAtTimestamp = data['deletedAt'] as Timestamp?;
              final deletedAtString = deletedAtTimestamp != null
                  ? deletedAtTimestamp
                      .toDate()
                      .toLocal()
                      .toString()
                      .split('.')
                      .first
                  : 'Unknown';

              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 3,
                child: ListTile(
                  title: Text(name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('$desc\nDeleted at: $deletedAtString'),
                  isThreeLine: true,
                  trailing: _processingId == doc.id
                      ? const SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) {
                            if (value == 'restore') {
                              _restoreProject(doc.id, data);
                            } else if (value == 'delete') {
                              _deletePermanently(doc.id);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'restore',
                              child: ListTile(
                                leading: Icon(Icons.restore),
                                title: Text('Restore'),
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: ListTile(
                                leading: Icon(Icons.delete_forever,
                                    color: Colors.red),
                                title: Text('Delete Permanently',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
