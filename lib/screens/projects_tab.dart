import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectsTab extends StatelessWidget {
  final FirebaseFirestore firestore;

  const ProjectsTab({super.key, required this.firestore});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore.collection('projects').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final projects = snapshot.data!.docs;
        if (projects.isEmpty) {
          return const Center(child: Text('No projects found'));
        }

        return ListView.builder(
          itemCount: projects.length,
          itemBuilder: (context, index) {
            final data = projects[index].data() as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ListTile(
                title: Text(data['projectName'] ?? 'Unnamed Project'),
                subtitle: Text(data['description'] ?? 'No description'),
                trailing: Chip(
                  label: Text(data['status'] ?? ''),
                  backgroundColor: (data['status'] ?? '') == 'active'
                      ? Colors.green.shade100
                      : Colors.grey.shade200,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
