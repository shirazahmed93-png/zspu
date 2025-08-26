import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'manager_dashboard_screen.dart';
import 'manager_projects_screen.dart' as projects;
import 'manager_profile_screen.dart';
import 'manager_help_screen.dart';
import 'manager_notifications_screen.dart';
import '../../widgets/brand_app_bar.dart';
import 'package:zspu/screens/manager/manager_projects_screen.dart'
    hide ManagerProjectsScreen;

class ManagerHomeScreen extends StatefulWidget {
  const ManagerHomeScreen({super.key});

  @override
  State<ManagerHomeScreen> createState() => _ManagerHomeScreenState();
}

class _ManagerHomeScreenState extends State<ManagerHomeScreen>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;

  late final AnimationController _pageController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final Color _accentColor = const Color(0xFFE63946);

  @override
  void initState() {
    super.initState();

    _pageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fadeAnim =
        CurvedAnimation(parent: _pageController, curve: Curves.easeInOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0.1, 0), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _pageController, curve: Curves.easeOutCubic));

    _pageController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTap(int idx) {
    if (_selectedIndex == idx) return;
    setState(() {
      _selectedIndex = idx;
    });
    _pageController
      ..reset()
      ..forward();
  }

  String get _title {
    switch (_selectedIndex) {
      case 0:
        return "Dashboard";
      case 1:
        return "Projects";
      case 2:
        return "Profile";
      case 3:
        return "Help";
      default:
        return "";
    }
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const ManagerNotificationsScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(animation),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please login")),
      );
    }

    final pages = [
      const Dashboard(),
      const ManagerProjectsScreen(),
      const ManagerProfileScreen(),
      const ManagerHelpScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: BrandAppBar(
        pageName: _title,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: "Notifications",
            onPressed: _openNotifications,
          ),
        ],
      ),
      body: SlideTransition(
        position: _slideAnim,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: pages[_selectedIndex],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTap,
        selectedItemColor: _accentColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.work), label: "Projects"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          BottomNavigationBarItem(icon: Icon(Icons.help), label: "Help"),
        ],
      ),
    );
  }
}
