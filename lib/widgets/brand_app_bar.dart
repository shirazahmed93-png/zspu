import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BrandAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String pageName;
  final List<Widget>? actions;

  const BrandAppBar({super.key, required this.pageName, this.actions});

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF26547C),
      elevation: 6,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset('assets/logo.png', height: 32, width: 32),
              const SizedBox(width: 8),
              const Text('ZS Construction',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            ],
          ),
          Text(
            pageName,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Logout',
          onPressed: () async => await _signOut(context),
        ),
        if (actions != null) ...actions!,
      ],
    );
  }
}
