// File: lib/screens/notifications_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key, required FirebaseFirestore firestore});

  // Sample notification data
  final List<Map<String, String>> notifications = const [
    {
      'title': 'Project Update',
      'body': 'Your project has been approved.',
      'time': '2 hours ago',
    },
    {
      'title': 'New Message',
      'body': 'You have received a new message from your manager.',
      'time': 'Yesterday',
    },
    {
      'title': 'Payment Received',
      'body': 'Your payment for the last invoice was successful.',
      'time': '3 days ago',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.teal.shade700,
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Text(
                'No notifications at the moment.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const Divider(height: 24),
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return ListTile(
                  leading: const Icon(Icons.notifications, color: Colors.teal),
                  title: Text(
                    notification['title'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(notification['body'] ?? ''),
                  trailing: Text(
                    notification['time'] ?? '',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  onTap: () {
                    // Handle notification tap if required
                  },
                );
              },
            ),
    );
  }
}
