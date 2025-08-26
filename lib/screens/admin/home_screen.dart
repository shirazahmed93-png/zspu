import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = FirebaseAuth.instance.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      // User not logged in, redirect or show login prompt
      return const Scaffold(
        body: Center(child: Text('User not logged in. Please login.')),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        // Show loading spinner while waiting for data
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Handle errors or missing user data
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            body: Center(child: Text('User data not found.')),
          );
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>?;

        // Check if user is approved
        bool approved = userData?['approved'] == true;

        if (!approved) {
          // Not approved yet - show pending message
          return const Scaffold(
            appBar: null,
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Your account is pending approval. Please wait for an administrator to approve your account.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          );
        }

        // User is approved - determine role and show appropriate dashboard
        final role = userData?['role'] ?? 'client';

        Widget dashboardContent;
        if (role == 'manager') {
          dashboardContent = const ManagerDashboard();
        } else {
          dashboardContent = const ClientDashboard();
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Welcome ${userData?['displayName'] ?? ''}'),
          ),
          body: dashboardContent,
        );
      },
    );
  }
}

class ManagerDashboard extends StatelessWidget {
  const ManagerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Manager Dashboard - Customize your UI!'));
  }
}

class ClientDashboard extends StatelessWidget {
  const ClientDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Client Dashboard - Customize your UI!'));
  }
}
