// ignore_for_file: unused_field

import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class ManagerHelpScreen extends StatefulWidget {
  const ManagerHelpScreen({super.key});

  @override
  State<ManagerHelpScreen> createState() => _ManagerHelpScreenState();
}

class _ManagerHelpScreenState extends State<ManagerHelpScreen>
    with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late final AnimationController _fadeController;
  late final AnimationController _slideController;
  late final AnimationController _backgroundController;

  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _backgroundAnim;

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _slideController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _backgroundController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));

    _fadeAnim =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _backgroundAnim =
        CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut);

    _fadeController.forward();
    _slideController.forward();
    _backgroundController.forward();

    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _backgroundController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
            opacity: _backgroundAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: Column(
                children: [
                  // Tab bar
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: const Color(0xFF265471),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.grey.shade600,
                        tabs: const [
                          Tab(text: 'Ask Admin'),
                          Tab(text: 'My Projects'),
                          Tab(text: 'Chat History'),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _AskAdminTab(
                            fadeAnim: _fadeAnim, slideAnim: _slideAnim),
                        _MyProjectsTab(),
                        _ChatHistoryTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AskAdminTab extends StatefulWidget {
  final Animation<double> fadeAnim;
  final Animation<Offset> slideAnim;
  const _AskAdminTab({required this.fadeAnim, required this.slideAnim});
  @override
  State<_AskAdminTab> createState() => _AskAdminTabState();
}

class _AskAdminTabState extends State<_AskAdminTab> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String _category = 'General', _priority = 'Medium';
  File? _file;
  bool _submitting = false;

  final _categories = [
    'General',
    'Technical Issue',
    'Project Question',
    'Resource',
    'Safety',
    'Other'
  ];
  final _priorities = ['Low', 'Medium', 'High', 'Urgent'];

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final res = await picker.pickImage(source: ImageSource.gallery);
    if (res != null) setState(() => _file = File(res.path));
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final res = await picker.pickImage(source: ImageSource.camera);
    if (res != null) setState(() => _file = File(res.path));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final user = FirebaseAuth.instance.currentUser!;
    try {
      await FirebaseFirestore.instance.collection('help_requests').add({
        'managerId': user.uid,
        'title': _titleCtrl.text.trim(),
        'message': _msgCtrl.text.trim(),
        'category': _category,
        'priority': _priority,
        'status': 'Open',
        'fileName': _file?.path.split('/').last,
        'createdAt': FieldValue.serverTimestamp(),
        'isAnswered': false,
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Request submitted')));
      _formKey.currentState!.reset();
      setState(() => _file = null);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: widget.fadeAnim,
      child: SlideTransition(
        position: widget.slideAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF265471), Color(0xFF1e4a63)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.help_outline, size: 32, color: Colors.white),
                  SizedBox(height: 8),
                  Text('Need Help?',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  SizedBox(height: 4),
                  Text('Ask admin any questions or report issues',
                      style: TextStyle(fontSize: 16, color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Subject *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.title)),
                  validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                          labelText: 'Category', border: OutlineInputBorder()),
                      items: _categories
                          .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => _category = v!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _priority,
                      decoration: const InputDecoration(
                          labelText: 'Priority', border: OutlineInputBorder()),
                      items: _priorities
                          .map(
                              (p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (v) => setState(() => _priority = v!),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _msgCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                      labelText: 'Message *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.message)),
                  validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Row(children: [
                  OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text('Gallery')),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                      onPressed: _takePhoto,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Camera')),
                ]),
                if (_file != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Image.file(_file!, height: 120, fit: BoxFit.cover),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF265471),
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: _submitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Submit Request'),
                  ),
                )
              ]),
            )
          ]),
        ),
      ),
    );
  }
}

class _MyProjectsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Center(child: Text('Please login'));

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('projects')
          .where('assignedManagerIds', arrayContains: user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading projects'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final projects = snapshot.data!.docs;
        if (projects.isEmpty) {
          return const Center(
              child: Text('No projects assigned',
                  style: TextStyle(color: Colors.grey)));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: projects.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final data = projects[index].data()! as Map<String, dynamic>;
            final status = (data['status'] ?? '').toString().toUpperCase();
            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                    backgroundColor: const Color(0xFF265471),
                    child: Text((data['name'] ?? 'P')[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white))),
                title: Text(data['name'] ?? 'Unnamed',
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(data['description'] ?? '',
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: status == 'ACTIVE'
                        ? Colors.green.shade100
                        : status == 'COMPLETED'
                            ? Colors.blue.shade100
                            : Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(status,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text('Help: ${data['name']}'),
                    content:
                        const Text('Submit project-specific help request.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close')),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ChatHistoryTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Center(child: Text('Please login'));

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('help_requests')
          .where('managerId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading chat'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final requests = snapshot.data!.docs;
        if (requests.isEmpty) {
          return const Center(
              child: Text('No help requests yet',
                  style: TextStyle(color: Colors.grey)));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final data = requests[i].data()! as Map<String, dynamic>;
            final ts = (data['createdAt'] as Timestamp?)?.toDate();
            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading:
                    const Icon(Icons.chat_bubble_outline, color: Colors.purple),
                title: Text(data['title'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(data['message'] ?? '',
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: ts != null
                    ? Text('${ts.day}/${ts.month}/${ts.year}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey))
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}
