// File: lib/screens/notifications/notifications_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: const Color(0xFF26547C),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No notifications'));
          }
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              return ListTile(
                leading: Icon(_iconForType(data['type']), color: Colors.teal),
                title: Text(data['title'] ?? ''),
                subtitle: Text(data['body'] ?? ''),
                trailing: _actionForType(context, docs[i].id, data),
              );
            },
          );
        },
      ),
    );
  }

  IconData _iconForType(String? type) {
    switch (type) {
      case 'sign_in':
        return Icons.how_to_reg;
      case 'project_update':
        return Icons.update;
      case 'question':
        return Icons.help_outline;
      case 'rating':
        return Icons.star;
      default:
        return Icons.notifications;
    }
  }

  Widget? _actionForType(
      BuildContext ctx, String id, Map<String, dynamic> data) {
    switch (data['type']) {
      case 'sign_in':
        return ElevatedButton(
          onPressed: () {
            FirebaseFirestore.instance
                .collection('users')
                .doc(data['userId'])
                .update({'role': data['role'], 'approved': true});
            FirebaseFirestore.instance
                .collection('notifications')
                .doc(id)
                .update({'handled': true});
          },
          child: const Text('Approve'),
        );
      default:
        return null;
    }
  }
}
