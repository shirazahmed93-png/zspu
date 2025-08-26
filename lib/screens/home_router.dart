import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth/main_login_screen.dart';
import 'admin/admin_dashboard.dart';
import 'manager/manager_home_screen.dart';
// Add client screen import when ready

class HomeRouter extends StatelessWidget {
  const HomeRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData) {
          return const MainLoginScreen();
        }

        final user = snapshot.data!;

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
              return const MainLoginScreen();
            }

            final userData = userSnapshot.data!.data() as Map<String, dynamic>;
            final userRole = userData['role']?.toString().toLowerCase() ?? '';
            final isApproved = userData['approved'] ?? false;

            if (!isApproved) {
              return const WaitingApprovalScreen();
            }

            switch (userRole) {
              case 'admin':
                return const AdminDashboard();
              case 'manager':
                return const ManagerHomeScreen();
              case 'client':
                // return const ClientHomeScreen(); // Create this when ready
                return const Scaffold(
                  body: Center(
                    child: Text('Client Dashboard Coming Soon'),
                  ),
                );
              default:
                return const MainLoginScreen();
            }
          },
        );
      },
    );
  }
}

class WaitingApprovalScreen extends StatelessWidget {
  const WaitingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZS Construction'),
        backgroundColor: const Color(0xFF265471),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.hourglass_empty,
                size: 80,
                color: Color(0xFF008080),
              ),
              SizedBox(height: 20),
              Text(
                'Account Pending Approval',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Your account is being reviewed by an administrator. You will receive access once approved.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
