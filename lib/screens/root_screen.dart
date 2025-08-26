import 'package:flutter/material.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zspu/screens/admin/admin_dashboard.dart';

import 'auth/main_login_screen.dart';

import 'admin/admin_dashboard_screen.dart'; // AdminDashboard class

import 'manager/manager_home_screen.dart'; // ManagerDashboardScreen class

import 'client/client_dashboard_screen.dart'; // ClientDashboardScreen class

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen>
    with SingleTickerProviderStateMixin {
  User? user;
  String? role;
  bool loading = true;
  late final Stream<User?> authStateChanges;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    authStateChanges = FirebaseAuth.instance.authStateChanges();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeIn);

    _animationController.forward();

    authStateChanges.listen((user) async {
      if (!mounted) return;

      setState(() {
        loading = true;
        this.user = user;
      });

      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        final fetchedRole = doc.data()?['role'] as String?;

        // Added debug print here:
        print('User ${user.uid} role fetched: $fetchedRole');

        if (!mounted) return;
        setState(() {
          role = fetchedRole;
          loading = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          role = null;
          loading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: _buildScreenByRole(),
    );
  }

  Widget _buildScreenByRole() {
    if (user == null) {
      return const MainLoginScreen();
    }
    switch (role) {
      case 'admin':
        return const AdminDashboard();
      case 'manager':
        return const ManagerHomeScreen();
      case 'client':
        return const ClientDashboardScreen();
      default:
        return const Scaffold(
          body: Center(child: Text('Unknown role or role not set')),
        );
    }
  }
}
