import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ManagerNotificationsScreen extends StatefulWidget {
  const ManagerNotificationsScreen({super.key});

  @override
  State<ManagerNotificationsScreen> createState() =>
      _ManagerNotificationsScreenState();
}

class _ManagerNotificationsScreenState extends State<ManagerNotificationsScreen>
    with SingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _markAsRead(String notificationId, String userId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'readBy': FieldValue.arrayUnion([userId]),
      });
    } catch (_) {
      // ignore
    }
  }

  Future<void> _markAllAsRead(String userId) async {
    try {
      final query = await _firestore.collection('notifications').where(
          'targetUsers',
          arrayContainsAny: [userId, 'all']).where('readBy', whereNotIn: [
        [userId]
      ]).get();
      final batch = _firestore.batch();
      for (var doc in query.docs) {
        batch.update(doc.reference, {
          'readBy': FieldValue.arrayUnion([userId]),
        });
      }
      await batch.commit();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('All marked read')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error marking all read: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: const Color(0xFF265471),
        foregroundColor: Colors.white,
        actions: user != null
            ? [
                IconButton(
                  icon: const Icon(Icons.done_all),
                  tooltip: 'Mark all read',
                  onPressed: () => _markAllAsRead(user.uid),
                )
              ]
            : null,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: user == null
            ? const Center(child: Text('Please log in to view notifications'))
            : StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('notifications')
                    .where('targetUsers', arrayContainsAny: [user.uid, 'all'])
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    final err = snapshot.error;
                    if (err is FirebaseException &&
                        err.code == 'permission-denied') {
                      return const Center(
                          child: Text(
                              'You do not have permission to view notifications'));
                    }
                    return Center(child: Text('Error: $err'));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_none,
                              size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No notifications',
                              style:
                                  TextStyle(fontSize: 18, color: Colors.grey)),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: docs.length,
                    itemBuilder: (context, i) {
                      final doc = docs[i];
                      final data = doc.data() as Map<String, dynamic>;
                      final readBy = List<String>.from(data['readBy'] ?? []);
                      final isRead = readBy.contains(user.uid);
                      final createdAt =
                          (data['createdAt'] as Timestamp?)?.toDate();

                      IconData icon = Icons.notifications;
                      Color iconColor = Colors.blue;
                      switch ((data['type'] ?? '').toString().toLowerCase()) {
                        case 'project_assigned':
                          icon = Icons.work;
                          iconColor = Colors.green;
                          break;
                        case 'client_question':
                          icon = Icons.help_outline;
                          iconColor = Colors.orange;
                          break;
                        case 'admin_message':
                          icon = Icons.admin_panel_settings;
                          iconColor = Colors.purple;
                          break;
                        case 'project_update':
                          icon = Icons.update;
                          iconColor = Colors.blue;
                          break;
                        case 'system':
                          icon = Icons.system_update;
                          iconColor = Colors.grey;
                          break;
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: isRead ? 1 : 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: isRead
                              ? BorderSide.none
                              : BorderSide(
                                  color: iconColor.withOpacity(0.7), width: 1),
                        ),
                        child: ListTile(
                          onTap: () {
                            if (!isRead) _markAsRead(doc.id, user.uid);
                          },
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: iconColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(icon, color: iconColor, size: 20),
                          ),
                          title: Text(
                            data['title'] ?? 'Notification',
                            style: TextStyle(
                                fontWeight: isRead
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                                color: isRead
                                    ? Colors.grey.shade700
                                    : Colors.black),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if ((data['content'] ?? '').toString().isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    data['content'].toString(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: isRead
                                            ? Colors.grey.shade600
                                            : Colors.grey.shade800),
                                  ),
                                ),
                              if (createdAt != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    _formatTimestamp(createdAt),
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500),
                                  ),
                                ),
                            ],
                          ),
                          trailing: isRead
                              ? null
                              : Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                      color: iconColor, shape: BoxShape.circle),
                                ),
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}
