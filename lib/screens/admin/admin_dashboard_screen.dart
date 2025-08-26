// ignore_for_file: unused_field, unnecessary_cast

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

import '../../widgets/brand_app_bar.dart';
import 'package:zspu/screens/manager/manager_projects_screen.dart';
import 'package:zspu/screens/manager/manager_help_screen.dart';
import 'package:zspu/screens/manager/manager_notifications_screen.dart';

class _Dashboard extends StatefulWidget {
  const _Dashboard();

  @override
  State<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<_Dashboard> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late final AnimationController _fadeController;
  late final AnimationController _slideController;
  late final AnimationController _iconController;

  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  String greeting = '';
  String slogan = '';
  String userName = '';

  Timer? sloganTimer;
  int sloganIndex = 0;
  final List<String> slogans = [
    "Lead with passion 🚀",
    "Care makes the difference 💡",
    "Manage with heart ❤️",
    "Build success daily 🏗️",
    "Turn challenges into wins 👊",
    "Progress beats perfection ✅",
    "Plan smart, act fast 🔧",
    "Energy fuels leadership ⚡",
    "Your passion drives change 🌍",
    "Inspire and achieve 🏆",
    "Consistency is key 📈",
    "Confidence empowers teams 💪",
    "Focus and conquer 🎯",
    "Grow stronger together 🤝",
    "Small steps, big impact 🚶‍♂️",
    "Dream it, do it 🔥",
    "Lead by example 👑",
    "Create with care 🛠️",
    "Vision fuels progress 🌟",
    "Motivate, manage, move forward ⚡",
    "Challenge creates growth 🌱",
    "Build with pride 🏅",
    "Passion powers projects 🔥",
    "Stay sharp, stay ahead 🧠",
    "Teamwork wins games 🤜🤛",
    "Your effort counts 💥",
    "Drive results daily 🚗",
    "Adapt, improve, succeed 🔄",
    "Lead with integrity ✊",
    "Focus defines success 🎯",
    "Positive energy wins ✨",
    "Believe and achieve 💫",
    "Every day is progress 📆",
    "Strive for excellence 🥇",
    "Keep momentum going 🏃‍♂️",
    "Empower and inspire 🌈",
    "Success loves speed ⚡",
    "Stay motivated, keep moving 🚀",
    "Leadership grows leaders 🌳",
    "Innovate and elevate 🚀",
    "Passion turns plans to reality 🔥",
    "Organize, prioritize, conquer 📋",
    "Keep goals in sight 👀",
    "Your team, your strength 💪",
    "Build bridges, not walls 🌉",
    "Every detail counts 🔎",
    "Manage with empathy ❤️",
    "Lead with vision 👓",
    "Believe in your impact 🌟",
    "Action creates change ⚡",
    "Effort creates rewards 🏆",
    "Step up and lead 🔝",
    "Drive progress daily 🚗",
    "Stay focused, stay winning 🎯",
    "Confidence builds teams 🛡️",
    "Succeed together 🤝",
    "Challenge sparks innovation 💡",
    "Turn ideas into action 🎬",
    "Manage with care 🛠️",
    "Stay hungry, stay humble 🍽️",
    "Lead with courage 🦁",
    "Build your legacy 🏛️",
    "Passion is your power 🔥",
    "Every task matters 📌",
    "Motivation fuels success ⛽",
    "Keep climbing higher 🧗‍♂️",
    "Great leaders inspire 🌟",
    "Drive change every day 🚗",
    "Focus fuels progress 🔥",
    "Lead with heart and mind ❤️🧠",
    "Stay resilient, keep going 💪",
    "Build trust everyday 🤝",
    "Success is a journey 🛤️",
    "Motivate with purpose 🎯",
    "Turn goals into gains 💰",
    "Lead with respect 🤝",
    "Drive your dreams 🌙",
    "Create, motivate, innovate 💡",
    "Stay positive, lead strong ☀️",
    "Fuel your fire 🔥",
    "Lead to empower 👑",
    "Every challenge is opportunity 🌈",
    "Your passion, your power 🚀",
    "Motivation never quits 🔋",
    "Push limits, break barriers 🚧",
    "Drive progress with passion 🏃‍♂️",
    "Build strength in unity 🤜🤛",
    "Lead by doing 👟",
    "Stay inspired, inspire others ✨",
    "Greatness starts here 🌟",
    "Every day is a new chance 🌞",
    "Create impact daily 🛠️",
    "Lead the way forward 🛤️",
    "Fuel dreams with action 🌠",
    "Stay driven, stay focused 🎯",
    "Spark growth together 🌱",
    "Your vision, your impact 👓",
    "Motivate with energy ⚡",
    "Build more than structures 🏗️",
    "Create success stories 📖",
    "Lead passionately ❤️",
    "Stay strong, lead stronger 🦾",
    "Turn effort into results 🎯",
    "Elevate your team ⬆️",
    "Drive success daily 🚗",
    "Inspire with every step 👣",
    "Build with care 🛠️",
    "Lead with clarity 👓",
    "Make every moment count ⏳",
    "Push for progress 🚀",
    "Motivate, elevate, create 🔥",
    "Lead with resilience 💪",
    "Stay focused, lead forward ➡️",
    "Build strength, build trust 🤝",
    "Turn ideas into impact 💡",
    "Drive excellence daily 🏅",
    "Create a legacy 🌟",
    "Motivate your team to win 🏆",
    "Lead with purpose 🎯",
    "Stay hungry for success 🍽️",
    "Empower your team daily 👊",
    "Build dreams one brick at a time 🧱",
    "Lead with passion and care ❤️",
    "Turn challenges into triumphs 🏅",
    "Drive success with heart 💓",
    "Stay positive, lead somewhere 🌈",
    "Create more than buildings 🏗️",
    "Lead, inspire, achieve 🏆",
    "Build the future today 🌅",
    "Fuel your fire with passion 🔥",
    "Stay strong through challenges 💪",
    "Motivate, manage, master 🛠️",
    "Lead with energy ⚡",
    "Inspire greatness daily 🌟",
    "Build trust through action 🤝",
    "Turn effort into excellence ✅",
    "Drive your vision forward 👓",
    "Stay focused on the prize 🎯",
    "Lead with strength and heart ❤️",
    "Empower your team to excel 🌟",
    "Build success with passion 🚀",
    "Motivate to innovate 💡",
    "Stay dedicated, stay winning 🏆",
    "Lead with confidence 💪",
    "Create progress with purpose 🎯",
    "Drive teamwork daily 🤜🤛",
    "Build more than just projects 🏗️",
    "Lead with kindness ❤️",
    "Turn determination into success 🏅",
    "Stay committed to greatness 🌟",
    "Motivate, achieve, repeat 🔄",
    "Lead with clear vision 👓",
    "Create success with care 🛠️",
    "Drive results with passion 🔥",
    "Stay motivated through challenges 💪",
    "Build a legacy of trust 🤝",
    "Lead boldly, inspire greatly 👑",
    "Turn ideas into achievements 🏆",
    "Motivate your team every day ⚡",
    "Stay focused, stay unstoppable 🚀",
    "Create impact with your leadership 🌍",
    "Build more than just structures 🏗️",
    "Lead with heart and soul ❤️",
    "Drive progress with energy ⚡",
    "Stay inspired, keep leading 🌟",
    "Motivate through action 🛠️",
    "Lead to uplift and empower 🤝",
    "Create success one step at a time 🚶‍♂️",
    "Build dreams, lead with care 🏗️",
    "Turn goals into victories 🏆",
    "Stay positive, lead forward ☀️",
    "Motivate your team to greatness 🌟",
    "Lead with passion and purpose 🔥",
    "Create progress with your vision 👓",
    "Drive success with teamwork 🤜🤛",
    "Stay strong, stay motivated 💪",
    "Build trust, build success 🤝",
    "Lead with courage and confidence 🦁",
    "Motivate to exceed expectations ⭐",
    "Create impact that lasts 🌍",
    "Drive your dreams to reality 🚀",
    "Stay focused and fearless 🎯",
    "Build the future with heart ❤️",
    "Lead with energy and dedication ⚡",
    "Motivate every day to win 🏅",
    "Create success with resilience 💪",
    "Drive progress with passion 🔥",
    "Stay inspired, stay leading 🌟",
    "Build strong teams, build success 🤝",
    "Lead to inspire change 🌈",
    "Motivate with clarity and focus 👓",
    "Create, lead, succeed 🏆",
    "Drive excellence, deliver results 🚗",
    "Stay motivated, achieve greatness 🌟",
    "Build with care and pride 🛠️",
    "Lead to empower your team 👊",
    "Motivate through challenges 💪",
    "Create success, inspire others ✨",
    "Drive progress, stay focused 🎯",
    "Stay strong, lead with heart ❤️",
    "Build a legacy through leadership 🏛️",
    "Lead with passion every day 🔥",
    "Motivate to make a difference 🌍",
    "Create success with team spirit 🤼‍♂️",
    "Drive your vision, build greatness 🚀",
    "Stay focused, stay motivated 📈",
    "Build with purpose, lead with pride 🏗️",
    "Lead with integrity and care 🤝",
    "Motivate, inspire, achieve 🌟",
    "Create, lead, motivate 🔥",
    "Drive progress with heart ❤️",
    "Stay motivated, lead strong 💪",
    "Build success one step at a time 👣",
    "Lead to inspire and empower 🌈",
    "Motivate daily, dream big 🌠",
    "Create impact with focus 🎯",
    "Drive dreams to reality 🚗",
    "Stay focused, achieve success 🏆",
    "Build a future worth leading 🏗️",
    "Lead with courage and conviction 🦁",
    "Motivate, manage, succeed 🔧",
    "Create success through teamwork 🤝",
    "Drive progress with passion and care ❤️",
    "Stay motivated, lead with strength 🦾",
    "Build strong roots for future growth 🌳",
  ];

  @override
  void initState() {
    super.initState();
    setupGreeting();
    initAnimations();
    initIconAnimation();
    fetchUserName();
    startSloganRotation();
  }

  void setupGreeting() {
    final hour = DateTime.now().hour;
    greeting = hour < 12
        ? "Good Morning"
        : (hour < 17 ? "Good Afternoon" : "Good Evening");
  }

  void initAnimations() {
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _slideController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeAnim =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.elasticOut),
    );
    _fadeController.forward();
    _slideController.forward();
  }

  void initIconAnimation() {
    _iconController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _iconController.forward(); // Animate once on load
  }

  Future<void> fetchUserName() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        setState(() {
          userName = doc.data()?['displayName'] ?? '';
        });
      }
    }
  }

  void startSloganRotation() {
    slogan = slogans.first;
    sloganIndex = 0;
    sloganTimer?.cancel();
    sloganTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {
        sloganIndex = (sloganIndex + 1) % slogans.length;
        slogan = slogans[sloganIndex];
      });
    });
  }

  void openScreen(String name) {
    if (name == 'Pending Questions') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const ManagerHelpScreen()));
    } else if (name == 'Notifications') {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const ManagerNotificationsScreen()));
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _iconController.dispose();
    sloganTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) return const Center(child: Text("Please login"));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting & user info with slogan animation
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF265471), Color(0xFF265471)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 5)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting,
                      style:
                          const TextStyle(fontSize: 28, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(userName,
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber)),
                  const SizedBox(height: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 800),
                    transitionBuilder: (child, anim) => SlideTransition(
                      position: Tween<Offset>(
                              begin: const Offset(0, 0.3), end: Offset.zero)
                          .animate(anim),
                      child: FadeTransition(opacity: anim, child: child),
                    ),
                    child: DefaultTextStyle(
                      key: ValueKey(slogan),
                      style: const TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: Colors.amberAccent),
                      child: AnimatedTextKit(
                        isRepeatingAnimation: false,
                        totalRepeatCount: 1,
                        animatedTexts: [
                          TypewriterAnimatedText(slogan,
                              speed: const Duration(milliseconds: 100)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Stats grid
            StreamBuilder(
              stream: _firestore
                  .collection('projects')
                  .where('assignedManagerIds', arrayContains: user.uid)
                  .snapshots(),
              builder: (context, projectSnapshot) {
                final projects = projectSnapshot.data?.docs ?? [];
                return StreamBuilder(
                  stream: _firestore
                      .collection('notifications')
                      .where('targetUsers', arrayContainsAny: [
                    user.uid,
                    'all'
                  ]).where('readBy', whereNotIn: [
                    [user.uid]
                  ]).snapshots(),
                  builder: (context, notificationSnapshot) {
                    final notifications = notificationSnapshot.data?.docs ?? [];
                    return StreamBuilder(
                      stream: _firestore
                          .collection('project_questions')
                          .where('projectManagerId', isEqualTo: user.uid)
                          .where('isAnswered', isEqualTo: false)
                          .snapshots(),
                      builder: (context, questionSnapshot) {
                        final questions = questionSnapshot.data?.docs ?? [];

                        final stats = [
                          [
                            'Active Projects',
                            projects
                                .where((doc) =>
                                    (doc['status'] ?? '')
                                        .toString()
                                        .toLowerCase() ==
                                    'active')
                                .length,
                            Icons.work,
                            Colors.green
                          ],
                          [
                            'Total Projects',
                            projects.length,
                            Icons.folder,
                            Colors.blue
                          ],
                          [
                            'Pending Questions',
                            questions.length,
                            Icons.help_outline,
                            Colors.orange
                          ],
                          [
                            'Notifications',
                            notifications.length,
                            Icons.notifications,
                            Colors.purple
                          ],
                        ];

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 15,
                            crossAxisSpacing: 15,
                            childAspectRatio: 1.4,
                          ),
                          itemCount: stats.length,
                          itemBuilder: (context, index) {
                            final stat = stats[index];
                            final isClickable =
                                stat[0] == 'Pending Questions' ||
                                    stat[0] == 'Notifications';

                            Widget tile = Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              decoration: BoxDecoration(
                                color: (stat[3] as Color).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ScaleTransition(
                                    scale: Tween<double>(begin: 0.7, end: 1)
                                        .animate(
                                      CurvedAnimation(
                                          parent: _fadeController,
                                          curve: Curves.easeOutBack),
                                    ),
                                    child: Icon(stat[2] as IconData,
                                        size: 36, color: stat[3] as Color),
                                  ),
                                  const SizedBox(height: 8),
                                  Flexible(
                                    child: Text(
                                      stat[0] as String,
                                      textAlign: TextAlign.center,
                                      softWrap: true,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: stat[3] as Color),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${stat[1]}',
                                    style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: stat[3] as Color),
                                  ),
                                ],
                              ),
                            );

                            if (isClickable) {
                              return GestureDetector(
                                onTap: () => openScreen(stat[0] as String),
                                child: tile,
                              );
                            } else {
                              return tile;
                            }
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            _buildTodayActivities(),

            const SizedBox(height: 20),

            _buildRecentUpdates(),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayActivities() {
    final user = _auth.currentUser;
    if (user == null) return const SizedBox();

    return StreamBuilder(
      stream: _firestore
          .collection('daily_reports')
          .where('managerId', isEqualTo: user.uid)
          .where('date',
              isEqualTo: DateTime.now().toIso8601String().split("T")[0])
          .snapshots(),
      builder: (context, snapshot) {
        final activities = snapshot.data?.docs ?? [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Today's Activities",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            if (activities.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.blue.shade50,
                    border: Border.all(color: Colors.blue.shade200)),
                child: const Center(
                  child: Text("No activities reported today",
                      style: TextStyle(fontSize: 16, color: Colors.blue)),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activities.length,
                itemBuilder: (context, index) {
                  final data = activities[index].data() as Map<String, dynamic>;
                  final isStart = data['type'] == 'start';
                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isStart
                            ? Colors.green.shade100
                            : Colors.red.shade100,
                        child: Icon(isStart ? Icons.play_arrow : Icons.stop,
                            color: isStart ? Colors.green : Colors.red),
                      ),
                      title: Text(data['title'] ?? ""),
                      subtitle: Text(data['description'] ?? ""),
                      trailing: Text(
                        data['timestamp'] != null
                            ? (data['timestamp'] as Timestamp)
                                .toDate()
                                .toLocal()
                                .toString()
                                .substring(11, 16)
                            : "",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildRecentUpdates() {
    final user = _auth.currentUser;
    if (user == null) return const SizedBox();

    return StreamBuilder(
      stream: _firestore
          .collection('project_updates')
          .where('managerId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        final updates = snapshot.data?.docs ?? [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Recent Updates",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            if (updates.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade50,
                    border: Border.all(color: Colors.grey.shade200)),
                child: const Center(
                  child: Text("No recent updates",
                      style: TextStyle(fontSize: 16, color: Colors.grey)),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: updates.length,
                itemBuilder: (context, index) {
                  final data = updates[index].data() as Map<String, dynamic>;
                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(16)),
                        child: const Icon(
                          Icons.update,
                          color: Colors.blue,
                        ),
                      ),
                      title: Text(data['title'] ?? ""),
                      subtitle: Text(data['description'] ?? ""),
                      trailing: data['createdAt'] != null
                          ? Text(
                              (data['createdAt'] as Timestamp)
                                  .toDate()
                                  .toLocal()
                                  .toString()
                                  .split(" ")[0],
                              style: const TextStyle(fontSize: 12),
                            )
                          : null,
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
