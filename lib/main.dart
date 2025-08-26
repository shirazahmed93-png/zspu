// File: lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'screens/splash_screen.dart';
import 'screens/home_router.dart';
import 'screens/auth/main_login_screen.dart';
import 'screens/admin/home_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/manager/manager_home_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase initialization will be handled by SplashScreen
  // await Firebase.initializeApp(); // Removed as handled in SplashScreen

  // Initialize push notifications after Firebase setup is done
  // This will be triggered inside SplashScreen now
  // await NotificationService.initialize(); // Removed

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZS Construction',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        primaryColor: const Color(0xFF265471),
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF265471),
          foregroundColor: Colors.white,
          elevation: 1,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF008080),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
      debugShowCheckedModeBanner: false,

      // Initial route is SplashScreen where Firebase is initialized
      home: const SplashScreen(),

      // App routes
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const MainLoginScreen(),
        '/home': (context) => const HomeRouter(), // This should be HomeRouter
        '/admin': (context) => const AdminDashboard(),
        '/manager': (context) => const ManagerHomeScreen(),
      },

      onUnknownRoute: (settings) {
        // Fallback route
        return MaterialPageRoute(
          builder: (context) => const SplashScreen(),
        );
      },
    );
  }
}
