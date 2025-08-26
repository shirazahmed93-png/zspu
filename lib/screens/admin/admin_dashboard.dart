import 'package:badges/badges.dart' as badges;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../widgets/brand_app_bar.dart'; // adjust path accordingly
import '../notifications/notifications_screen.dart';
import 'assign_screen.dart';
import 'project_screen.dart' as project;
import 'users_screen.dart' as users;

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Color _bg = const Color(0xFFF4F7FA);
  final Color _primary = const Color(0xFF265471);
  final Color _accent = const Color(0xFFE63946);
  final Color _success = const Color(0x00ff2a9f);
  final Color _warning = const Color(0xFFF4A261);
  final Color _info = const Color(0xFF45739D);

  int pendingApprovalsCount = 0;
  int unreadNotificationsCount = 0;

  late final List<Widget> tabs;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 4, vsync: this);

    // Trigger rebuild on tab change if necessary
    _tabController.addListener(() {
      setState(() {});
    });

    // Initialize tabs once with PageStorageKeys to preserve widget states
    tabs = [
      KeyedSubtree(
        key: const PageStorageKey('overviewTab'),
        child: _buildOverview(context),
      ),
      const KeyedSubtree(
        key: PageStorageKey('usersTab'),
        child: users
            .UsersScreen(), // Ensure UsersScreen uses AutomaticKeepAliveClientMixin
      ),
      const KeyedSubtree(
        key: PageStorageKey('projectsTab'),
        child: project
            .ProjectScreen(), // Ensure ProjectScreen uses AutomaticKeepAliveClientMixin
      ),
      const KeyedSubtree(
        key: PageStorageKey('assignTab'),
        child:
            AssignScreen(), // Ensure AssignScreen uses AutomaticKeepAliveClientMixin
      ),
    ];

    // Listen for pending approvals count to update badge
    _firestore
        .collection('users')
        .where('approved', isEqualTo: false)
        .snapshots()
        .listen((snapshot) {
      if (mounted) {
        setState(() {
          pendingApprovalsCount = snapshot.docs.length;
          unreadNotificationsCount = pendingApprovalsCount;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _getTitle() {
    switch (_tabController.index) {
      case 0:
        return 'Dashboard Overview';
      case 1:
        return 'Users';
      case 2:
        return 'Projects';
      case 3:
        return 'Assign';
      default:
        return '';
    }
  }

  void _onNotificationPressed() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('You have $unreadNotificationsCount pending approvals'),
      action: SnackBarAction(
        label: 'View',
        onPressed: () {
          _tabController.animateTo(3);
        },
      ),
    ));
  }

  void _navigate(int index) {
    _tabController.animateTo(index);
  }

  Widget _buildStatTile(int index, IconData icon, String label, int value,
      Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.5, end: 1.0),
        duration: Duration(milliseconds: 300 + index * 100),
        curve: Curves.easeOut,
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: Opacity(opacity: scale, child: child),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(2, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: color),
              const SizedBox(height: 10),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverview(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('users').snapshots(),
      builder: (context, snapshotUsers) {
        if (!snapshotUsers.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return StreamBuilder<QuerySnapshot>(
          stream: _firestore.collection('projects').snapshots(),
          builder: (context, snapshotProjects) {
            if (!snapshotProjects.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final users = snapshotUsers.data!.docs;
            final projects = snapshotProjects.data!.docs;

            int totalUsers = users.length;
            int totalManagers = users
                .where((u) =>
                    (u.data() as Map<String, dynamic>)['role']
                        ?.toString()
                        .toLowerCase() ==
                    'manager')
                .length;
            int totalClients = users
                .where((u) =>
                    (u.data() as Map<String, dynamic>)['role']
                        ?.toString()
                        .toLowerCase() ==
                    'client')
                .length;
            int totalProjects = projects.length;
            int activeProjects = projects
                .where((p) =>
                    (p.data() as Map<String, dynamic>)['status']
                        ?.toString()
                        .toLowerCase() ==
                    'active')
                .length;

            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              children: [
                Text('Dashboard Overview',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildStatTile(0, Icons.people, "Total Users", totalUsers,
                        _primary, () => _navigate(1)),
                    _buildStatTile(1, Icons.work, "Projects", totalProjects,
                        _success, () => _navigate(2)),
                    _buildStatTile(2, Icons.admin_panel_settings, "Managers",
                        totalManagers, _accent, () => _navigate(1)),
                    _buildStatTile(3, Icons.person, "Clients", totalClients,
                        _warning, () => _navigate(1)),
                    _buildStatTile(4, Icons.timeline, "Active Projects",
                        activeProjects, _info, () => _navigate(2)),
                  ],
                ),
                const SizedBox(height: 40),
                Text('Recent Activity',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                _buildRecentActivity(),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildRecentActivity() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('notifications')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Text('No recent activity'),
          );
        }

        final docs = snapshot.data!.docs;

        return SizedBox(
          height: 140,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final title = data['title'] ?? 'Update';
              final content = data['content'] ?? '';
              final timestamp = data['createdAt'] as Timestamp?;
              var dateStr = 'Unknown Date';
              if (timestamp != null) {
                final dt = timestamp.toDate();
                dateStr = "${dt.day}/${dt.month}/${dt.year}";
              }
              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 3,
                child: Container(
                  width: 220,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(content,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14)),
                      const Spacer(),
                      Text(dateStr,
                          style: TextStyle(
                              fontSize: 12, color: _primary.withOpacity(0.7))),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: BrandAppBar(
        pageName: _getTitle(),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: badges.Badge(
              position: badges.BadgePosition.topEnd(top: -4, end: 0),
              showBadge: unreadNotificationsCount > 0,
              badgeContent: Text(
                unreadNotificationsCount.toString(),
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
              child: IconButton(
                  icon: const Icon(Icons.notifications),
                  onPressed: _onNotificationPressed),
            ),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: tabs,
      ),
      bottomNavigationBar: Material(
        color: Colors.white,
        child: TabBar(
          controller: _tabController,
          labelColor: _accent,
          unselectedLabelColor: _primary.withOpacity(0.7),
          indicatorColor: _accent,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: 'Overview'),
            Tab(icon: Icon(Icons.group), text: 'Users'),
            Tab(icon: Icon(Icons.work), text: 'Projects'),
            Tab(icon: Icon(Icons.assignment), text: 'Assign'),
          ],
        ),
      ),
    );
  }
}
