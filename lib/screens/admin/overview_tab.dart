import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OverviewTab extends StatelessWidget {
  final FirebaseFirestore firestore;

  const OverviewTab({super.key, required this.firestore});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore.collection('users').snapshots(),
      builder: (context, snapshotUsers) {
        if (!snapshotUsers.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return StreamBuilder<QuerySnapshot>(
          stream: firestore.collection('projects').snapshots(),
          builder: (context, snapshotProjects) {
            if (!snapshotProjects.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final users = snapshotUsers.data!.docs;
            final projects = snapshotProjects.data!.docs;

            final int totalUsers = users.length;

            final int totalManagers = users.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return (data['role'] ?? '').toString().toLowerCase() == 'manager';
            }).length;

            final int totalClients = users.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return (data['role'] ?? '').toString().toLowerCase() == 'client';
            }).length;

            final int totalProjects = projects.length;

            final int activeProjects = projects.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return (data['status'] ?? '').toString().toLowerCase() ==
                  'active';
            }).length;

            Widget buildStatCard(
                String title, String count, IconData icon, Color color) {
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 40, color: color),
                      const SizedBox(height: 10),
                      Text(count,
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(title,
                          style:
                              TextStyle(color: Colors.grey[700], fontSize: 16)),
                    ],
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Dashboard Overview',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                          width: (MediaQuery.of(context).size.width - 48) / 2,
                          child: buildStatCard(
                              'Total Users',
                              totalUsers.toString(),
                              Icons.people,
                              Colors.blue)),
                      SizedBox(
                          width: (MediaQuery.of(context).size.width - 48) / 2,
                          child: buildStatCard(
                              'Projects',
                              totalProjects.toString(),
                              Icons.work,
                              Colors.green)),
                      SizedBox(
                          width: (MediaQuery.of(context).size.width - 48) / 2,
                          child: buildStatCard(
                              'Managers',
                              totalManagers.toString(),
                              Icons.engineering,
                              Colors.orange)),
                      SizedBox(
                          width: (MediaQuery.of(context).size.width - 48) / 2,
                          child: buildStatCard(
                              'Clients',
                              totalClients.toString(),
                              Icons.person,
                              Colors.purple)),
                      SizedBox(
                          width: (MediaQuery.of(context).size.width - 48) / 2,
                          child: buildStatCard(
                              'Active Projects',
                              activeProjects.toString(),
                              Icons.trending_up,
                              Colors.teal)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
