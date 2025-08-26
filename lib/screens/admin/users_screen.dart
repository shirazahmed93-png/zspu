import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  final Color accentColor = const Color(0xff008080);
  final Color managerColor = Colors.orange;

  @override
  bool get wantKeepAlive => true;

  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  int selectedIndex = 0; // 0 for Clients, 1 for Managers

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fadeAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void onTabTapped(int index) {
    if (index == selectedIndex) return;
    setState(() {
      selectedIndex = index;
      _animationController.reset();
      _animationController.forward();
    });
  }

  Stream<int> userCountStream(String role) {
    return FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: role)
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  Icon _getSigninIcon(String? signIn) {
    if (signIn == null) {
      return const Icon(Icons.person_outline, color: Colors.grey);
    }
    if (signIn.toLowerCase() == 'google') {
      return const Icon(Icons.account_circle, color: Colors.red);
    } else if (signIn.toLowerCase() == 'phone') {
      return const Icon(Icons.phone_android, color: Colors.green);
    }
    return const Icon(Icons.person_outline, color: Colors.grey);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // for AutomaticKeepAliveClientMixin

    final List<Map<String, dynamic>> tabs = [
      {'label': 'Clients', 'role': 'client', 'color': accentColor},
      {'label': 'Managers', 'role': 'manager', 'color': managerColor},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(tabs.length, (i) {
              final isSelected = (i == selectedIndex);
              final currentColor = tabs[i]['color'] as Color;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTabTapped(i),
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      final scale = isSelected ? _scaleAnimation.value : 1.0;
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? currentColor.withOpacity(0.15)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? currentColor
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: currentColor.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(1, 5),
                                    ),
                                  ]
                                : [],
                          ),
                          child: StreamBuilder<int>(
                            stream: userCountStream(tabs[i]['role']),
                            builder: (context, snapshot) {
                              final count = snapshot.data ?? 0;
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    tabs[i]['label'],
                                    style: TextStyle(
                                      color: currentColor,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    child: Text(
                                      '$count',
                                      key: ValueKey(count),
                                      style: TextStyle(
                                        color: currentColor,
                                        fontSize: 36,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .where('role', isEqualTo: tabs[selectedIndex]['role'])
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          'No ${tabs[selectedIndex]["label"]} found.',
                          style: const TextStyle(
                              fontSize: 18,
                              fontStyle: FontStyle.italic,
                              color: Colors.black45),
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>? ?? {};
                      final name = data['displayName'] ?? 'Unnamed';
                      final email = data['email'] ?? '';
                      final phone = data['phone'] ?? '';
                      final approved = data['approved'] == true;
                      final signIn = data['signin_method'] ?? '';

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              tabs[selectedIndex]['color'] as Color,
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '?',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 17),
                            ),
                            const SizedBox(width: 8),
                            if (!approved)
                              const Chip(
                                label: Text("Pending",
                                    style: TextStyle(fontSize: 11)),
                                backgroundColor: Colors.redAccent,
                                labelStyle: TextStyle(color: Colors.white),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                        subtitle: Text(
                          email + (phone.isNotEmpty ? ' • $phone' : ''),
                          style: const TextStyle(fontSize: 14),
                        ),
                        trailing: _getSigninIcon(signIn),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
