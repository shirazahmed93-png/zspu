import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

import '../../widgets/brand_app_bar.dart';
import 'manager_help_screen.dart';
import 'manager_notifications_screen.dart';
import 'manager_projects_screen.dart';

class StatItem {
  final String label;
  final int count;
  final IconData icon;
  final Color color;
  StatItem(this.label, this.count, this.icon, this.color);
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late final AnimationController _fadeController;
  late final AnimationController _iconController;
  late final AnimationController _backgroundController;
  late final Animation<double> _backgroundAnimation;

  String greeting = '';
  String slogan = '';
  String userName = '';

  Timer? sloganTimer;
  int sloganIndex = 0;
  final List<String> slogans = [
    "Let's build greatness! 🛠️💪",
    "Keep going, you've got this! 👷‍♂️🔥",
    "Strong work, strong team! 🤝✨",
    "Brick by brick, we shine! 🧱⭐",
    "Stay safe, work smart! ⚠️👍",
    "Build with pride every day! 🏗️😊",
    "Hard hats on, let's rock! 🎸👷‍♀️",
    "Your work shapes tomorrow! 🚧🌟",
    "Keep pushing, great things ahead! 💥👊",
    "Safety first, success follows! ⚠️🏅",
    "Build smart, build safe! 🧰⚡",
    "Every nail counts – you matter! 🔨❤️",
    "Teamwork builds dreams! 🤜🤛✨",
    "Your effort builds our future! 🌆💪",
    "Hands up if you're proud! 🙌🛠️",
    "Work hard, shine bright! 💡🔥",
    "Together we build legends! 🏢🌟",
    "Strong hands, strong heart! 💪❤️",
    "Keep building, keep smiling! 😊🧱",
    "Your sweat builds greatness! 💧🏗️",
    "Safety saves lives! Stay alert! ⚠️👁️",
    "Brick by brick, we rise! 🧱⬆️",
    "Hard work pays off! 💰🛠️",
    "Build with passion, lead with pride! ❤️🏆",
    "Your skills build success! 🎯🔧",
    "Stay strong, keep going! 💪🚀",
    "Every step counts! 👣🔨",
    "Build safe, work well! ⚠️👌",
    "Dream it, build it! 🌠🏗️",
    "We're stronger together! 🤗👷‍♂️",
    "Hard hats, big hearts! ❤️👷‍♀️",
    "Your hands create wonders! ✋💫",
    "Work smart, work safe! 🧠🦺",
    "Keep calm and build on! 😌🏗️",
    "Power up, build up! ⚡🔧",
    "Build with focus, finish with pride! 🎯🏆",
    "Stay steady, stay safe! 🛑🦺",
    "Great things take hard work! 💪🔨",
    "Lead the build, lead the team! 👷‍♂️🏅",
    "Hard work, big rewards! 💥🎉",
    "Safety is success! ⚠️🎯",
    "Build bright futures! 🌞🏗️",
    "Dig deep, rise high! ⛏️⬆️",
    "Keep your eyes on the prize! 👁️🏆",
    "Work hard, stay safe! 💪🦺",
    "Every build tells a story. 📖🧱",
    "One team, one build! 🤜🤛🏢",
    "Built strong, built proud! 💪🛠️",
    "Gear up, get going! ⚙️🚀",
    "Every brick builds pride! 🧱😊",
    "Work hard, dream big! 💪✨",
    "Stay safe, build strong! 🦺💥",
    "Together, we create wonders! 🌟👷‍♂️",
    "Strong team, strong build! 🤝🏗️",
    "Give your best, leave the rest! 🎯👌",
    "Built to last, built by you! 🛠️🏢",
    "Hard hats, hard work! 👷‍♀️🔥",
    "Your effort shapes the future! ⏳🏗️",
    "Build smart, finish strong! 🧠💪",
    "Keep the pace, win the race! 🏃‍♂️🏆",
    "Brick by brick, goal by goal! 🎯🧱",
    "Safety today, success tomorrow! ⚠️🎉",
    "Strong hands, steady hearts! ✋❤️",
    "Push limits, build dreams! 🚧🌈",
    "Work safe, work proud! 🦺😊",
    "Together we build better! 🤜🤛🏢",
    "Build the best, forget the rest! 🏆🛠️",
    "You are the building block! 🧱✨",
    "Stay sharp, stay safe! 🔪🦺",
    "Hard hats up, spirits high! 👷‍♂️😃",
    "One team, one vision! 👥🔨",
    "Plan well, build well! 📋🏗️",
    "Energy up, work strong! ⚡💪",
    "Build with heart, finish with pride! ❤️🎯",
    "Your work matters here! 🛠️🌟",
    "Work smart, build safe! 🧠🦺",
    "Step up, build smart! 👣🧱",
    "Keep grinding, keep shining! 💥✨",
    "Safety saves, work brave! ⚠️🦸",
    "Brick by brick, goal by goal! 🧱🥅",
    "Build safe, build smart! 🦺🧠",
    "Your strength builds success! 💪🏆",
    "Together we reach higher! 🤝⬆️",
    "Hard work fuels success! ⛽🔥",
    "Build bright, work tight! 🌞🛠️",
    "Stay safe, stay strong! 🦺💥",
    "Focus today, win tomorrow! 🎯🏆",
    "Build with passion, work with pride! ❤️👷‍♀️",
    "Strong foundation, strong future! 🏗️🌟",
    "Build steady, finish ready! 💪🔨",
    "Hustle hard, build harder! 💥🛠️",
    "Safety is our top tool! ⚠️🛠️",
    "Work hard, stay humble! 🙏💪",
    "Build smart, lead proud! 🧠🏅",
    "Together we build dreams! 🤗🏘️",
    "Keep moving, keep building! 🏃‍♂️🏗️",
    "Power in teamwork! ⚡🤝",
    "Every day, better than the last! 📅🔥",
    "Strong roots, tall dreams! 🌳🏙️",
    "Building tomorrow today! 🏗️⏳",
    "Hard work, big wins! 🛠️🏆",
    "Safety first, success always! 🦺✨",
    "Build with care, build with skill! 🧰🛠️",
    "Focused hands, stronger plans! 👋📐",
    "Brick by brick, we achieve! 🧱🎯",
    "Work together, win together! 🤝🥇",
    "Stay sharp, build smart! 🧠🔨",
    "Quality work, quality pride! 🛠️⭐",
    "Build it right, shine bright! 💡🏗️",
    "Your hands, our strength! ✋💪",
    "Keep calm and build on! 😌🚧",
    "Create, construct, conquer! 🚀🏢",
    "Rise and build! 🌅🔧",
    "Work safe, live well! 🦺❤️",
    "Build with respect, grow with trust! 🤝🏗️",
    "Come as workers, leave as builders! 👷‍♂️🏅",
    "Brick by brick, we build futures! 🧱🌟",
    "Focused effort, lasting results! 🎯🛠️",
    "Build safe, build smart! 🛡️🧠",
    "Your pride shines in every build! ✨🏗️",
    "From foundation to finish! 🏗️🎉",
    "Together, building success! 🤝🏆",
    "Hard hats, big goals! 🎯👷‍♀️",
    "Step by step, strong and steady! 👣💪",
    "Create, build, inspire! 🌟🛠️",
    "Vote for safety every day! ☑️🦺",
    "Strong hands, steady hearts! ✋❤️",
    "Build more than buildings! 🏢❤️",
    "Let's nail this! 🔨💥",
    "One team, one dream! 🤝✨",
    "Work safe, achieve more! 🦺🏆",
    "Your work builds legacies! 🏛️🔥",
    "Keep building, keep believing! 🙌🧱",
  ];

  @override
  void initState() {
    super.initState();
    setupGreeting();
    initAnimations();
    fetchUserName();
    startSloganRotation();
  }

  void setupGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      greeting = "Good Morning";
    } else if (hour < 17) {
      greeting = "Good Afternoon";
    } else {
      greeting = "Good Evening";
    }
  }

  void initAnimations() {
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _backgroundAnimation = CurvedAnimation(
      parent: _backgroundController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();
    _iconController.forward();
    _backgroundController.forward();
  }

  Future<void> fetchUserName() async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists && mounted) {
          setState(() {
            userName = doc.data()?['displayName'] ?? 'Manager';
          });
        }
      } catch (e) {
        setState(() {
          userName = 'Manager';
        });
      }
    }
  }

  void startSloganRotation() {
    if (slogans.isNotEmpty) {
      // Start with unique slogan based on current time (never repeats same on app open)
      final now = DateTime.now();
      sloganIndex = (now.millisecondsSinceEpoch ~/ 1000) % slogans.length;
      slogan = slogans[sloganIndex];

      sloganTimer?.cancel();

      // Calculate delay to sync with 20-second boundaries
      final delay = Duration(seconds: 20 - (now.second % 20));

      Timer(delay, () {
        _rotateSlogan();
        sloganTimer =
            Timer.periodic(const Duration(seconds: 20), (_) => _rotateSlogan());
      });
    }
  }

  void _rotateSlogan() {
    if (!mounted) return;
    setState(() {
      sloganIndex = (sloganIndex + 1) % slogans.length;
      slogan = slogans[sloganIndex];
    });
  }

  void openScreen(String name) {
    if (name == 'Active Projects' || name == 'Total Projects') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const ManagerProjectsScreen()));
    } else if (name == 'Pending Questions') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const ManagerHelpScreen()));
    } else if (name == 'Notifications') {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const ManagerNotificationsScreen()));
    }
  }

  Color _getOppositeColor(Color color) {
    if (color == Colors.green.withOpacity(0.7)) return Colors.green[800]!;
    if (color == Colors.blue.withOpacity(0.7)) return Colors.blue[800]!;
    if (color == Colors.orange.withOpacity(0.7)) return Colors.orange[800]!;
    if (color == Colors.purple.withOpacity(0.7)) return Colors.purple[800]!;
    return Colors.black87;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _iconController.dispose();
    _backgroundController.dispose();
    sloganTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) return const Center(child: Text('Please login'));

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF265471).withOpacity(0.1),
            Colors.white,
          ],
        ),
      ),
      child: SafeArea(
        child: FadeTransition(
          opacity: _backgroundAnimation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _backgroundController,
              curve: Curves.easeOutCubic,
            )),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with greeting, username, and animated slogan
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF265471).withOpacity(0.9),
                          const Color(0xFF1e4a63).withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF265471).withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(greeting,
                            style: const TextStyle(
                                fontSize: 28, color: Colors.white)),
                        const SizedBox(height: 4),
                        Text(userName,
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber)),
                        const SizedBox(height: 10),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 1000),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                      begin: const Offset(0, 0.5),
                                      end: Offset.zero)
                                  .animate(CurvedAnimation(
                                parent: anim,
                                curve: Curves.elasticOut,
                              )),
                              child: child,
                            ),
                          ),
                          child: DefaultTextStyle(
                            key: ValueKey(slogan),
                            style: const TextStyle(
                                fontSize: 16,
                                fontStyle: FontStyle.italic,
                                color: Colors.amberAccent),
                            child: AnimatedTextKit(
                              key: ValueKey(slogan),
                              isRepeatingAnimation: false,
                              totalRepeatCount: 1,
                              animatedTexts: [
                                TypewriterAnimatedText(slogan,
                                    speed: const Duration(milliseconds: 80))
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Stats grid with background animations and faded colors
                  StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection('projects')
                        .where('assignedManagerIds', arrayContains: user.uid)
                        .snapshots(),
                    builder: (context, projectSnapshot) {
                      final projects = projectSnapshot.data?.docs ?? [];
                      return StreamBuilder<QuerySnapshot>(
                        stream: _firestore.collection('notifications').where(
                            'targetUsers',
                            arrayContainsAny: [user.uid, 'all']).snapshots(),
                        builder: (context, notificationSnapshot) {
                          final notifications =
                              notificationSnapshot.data?.docs ?? [];
                          return StreamBuilder<QuerySnapshot>(
                            stream: _firestore
                                .collection('project_questions')
                                .where('projectManagerId', isEqualTo: user.uid)
                                .where('isAnswered', isEqualTo: false)
                                .snapshots(),
                            builder: (context, questionSnapshot) {
                              final questions =
                                  questionSnapshot.data?.docs ?? [];

                              final List<StatItem> stats = [
                                StatItem(
                                    'Active Projects',
                                    projects
                                        .where((doc) =>
                                            (doc.data() as Map<String,
                                                    dynamic>)['status']
                                                ?.toString()
                                                .toLowerCase() ==
                                            'active')
                                        .length,
                                    Icons.work,
                                    Colors.green.withOpacity(0.7)),
                                StatItem('Total Projects', projects.length,
                                    Icons.folder, Colors.blue.withOpacity(0.7)),
                                StatItem(
                                    'Pending Questions',
                                    questions.length,
                                    Icons.help_outline,
                                    Colors.orange.withOpacity(0.7)),
                                StatItem(
                                    'Notifications',
                                    notifications.length,
                                    Icons.notifications,
                                    Colors.purple.withOpacity(0.7)),
                              ];

                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: EdgeInsets.zero,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 1.3,
                                  mainAxisExtent: 155,
                                ),
                                itemCount: stats.length,
                                itemBuilder: (context, index) {
                                  final stat = stats[index];
                                  final textColor =
                                      _getOppositeColor(stat.color);

                                  Widget tile = TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0.0, end: 1.0),
                                    duration: Duration(
                                        milliseconds: 500 + 150 * index),
                                    builder: (context, value, child) {
                                      return Transform.translate(
                                        offset: Offset(0, 50 * (1 - value)),
                                        child: Opacity(
                                          opacity: value,
                                          child: Transform.scale(
                                              scale: value, child: child),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      height: 155,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.white,
                                            stat.color.withOpacity(0.05),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: stat.color.withOpacity(0.2),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                          const BoxShadow(
                                            color: Colors.black12,
                                            blurRadius: 4,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                        border: Border.all(
                                          color: stat.color.withOpacity(0.3),
                                          width: 1,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          ScaleTransition(
                                            scale: Tween<double>(
                                                    begin: 0.7, end: 1)
                                                .animate(
                                              CurvedAnimation(
                                                  parent: _fadeController,
                                                  curve: Curves.elasticOut),
                                            ),
                                            child: Icon(
                                              stat.icon,
                                              size: 45,
                                              color: textColor,
                                            ),
                                          ),
                                          const SizedBox(height: 15),
                                          Text(
                                            stat.label,
                                            textAlign: TextAlign.center,
                                            softWrap: true,
                                            maxLines: 2,
                                            overflow: TextOverflow.visible,
                                            style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: textColor,
                                                height: 1.25),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            '${stat.count}',
                                            style: TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.bold,
                                                color: textColor),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );

                                  // Make all tiles clickable
                                  return GestureDetector(
                                    onTap: () => openScreen(stat.label),
                                    child: tile,
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  _buildTodayActivities(),
                  const SizedBox(height: 24),
                  _buildRecentUpdates(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodayActivities() {
    final user = _auth.currentUser;
    if (user == null) return const SizedBox();

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Today's Activities",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.blue.shade50.withOpacity(0.8),
                  Colors.blue.shade100.withOpacity(0.3),
                ],
              ),
              border: Border.all(color: Colors.blue.shade200.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                "No activities reported today",
                style: TextStyle(fontSize: 16, color: Colors.blue),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentUpdates() {
    final user = _auth.currentUser;
    if (user == null) return const SizedBox();

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1000),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Recent Updates",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.grey.shade50.withOpacity(0.8),
                  Colors.grey.shade100.withOpacity(0.3),
                ],
              ),
              border: Border.all(color: Colors.grey.shade200.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                "No recent updates",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ManagerProjectsScreen with same UI and realtime Firebase sync
class ManagerProjectsScreen extends StatefulWidget {
  const ManagerProjectsScreen({super.key});
  @override
  State<ManagerProjectsScreen> createState() => _ManagerProjectsScreenState();
}

class _ManagerProjectsScreenState extends State<ManagerProjectsScreen>
    with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late final AnimationController _fadeController;
  late final AnimationController _backgroundController;
  late final Animation<double> _backgroundAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _backgroundController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _backgroundAnimation =
        CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut);
    _fadeController.forward();
    _backgroundController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null)
      return const Scaffold(body: Center(child: Text('Please login')));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Projects',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF265471),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF265471).withOpacity(0.1), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _backgroundAnimation,
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('projects')
                  .where('assignedManagerIds', arrayContains: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Error loading projects'));
                }
                if (!snapshot.hasData) {
                  return const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF265471)));
                }
                final projects = snapshot.data!.docs;
                if (projects.isEmpty) {
                  return const Center(
                    child: Text('No projects assigned',
                        style: TextStyle(fontSize: 18, color: Colors.grey)),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    final data = project.data() as Map<String, dynamic>;
                    final status = data['status']?.toString() ?? 'Unknown';
                    final statusColor = status.toLowerCase() == 'active'
                        ? Colors.green
                        : status.toLowerCase() == 'completed'
                            ? Colors.blue
                            : Colors.orange;

                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: Duration(milliseconds: 300 + index * 100),
                      builder: (context, value, child) {
                        return Transform.translate(
                          offset: Offset(0, 30 * (1 - value)),
                          child: Opacity(opacity: value, child: child),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white,
                              statusColor.withOpacity(0.05)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                                color: statusColor.withOpacity(0.2),
                                blurRadius: 6,
                                offset: const Offset(0, 3)),
                          ],
                          border:
                              Border.all(color: statusColor.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    data['name'] ?? 'Unnamed Project',
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    status.toUpperCase(),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              data['description'] ?? 'No description available',
                              style: const TextStyle(
                                  fontSize: 14, color: Colors.grey),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.location_on,
                                    size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    data['location'] ??
                                        'Location not specified',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey[600]),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
