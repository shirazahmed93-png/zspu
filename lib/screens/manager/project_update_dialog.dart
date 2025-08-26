import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ProjectUpdateDialog extends StatefulWidget {
  final String? selectedProjectId;
  const ProjectUpdateDialog({super.key, this.selectedProjectId});
  @override
  State<ProjectUpdateDialog> createState() => _ProjectUpdateDialogState();
}

class _ProjectUpdateDialogState extends State<ProjectUpdateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _storage = FirebaseStorage.instance;
  String? projectId;
  String updateType = 'update';
  List<File> images = [];
  bool submitting = false;

  @override
  void initState() {
    super.initState();
    projectId = widget.selectedProjectId;
  }

  Future<void> _pickImage(ImageSource src) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
        source: src, imageQuality: 80, maxWidth: 1920, maxHeight: 1080);
    if (file != null) setState(() => images.add(File(file.path)));
  }

  Future<List<String>> _uploadImages() async {
    List<String> urls = [];
    for (int i = 0; i < images.length; i++) {
      final path =
          'project_updates/${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
      final ref = _storage.ref().child(path);
      final snap = await ref.putFile(images[i]);
      urls.add(await snap.ref.getDownloadURL());
    }
    return urls;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || projectId == null) return;
    setState(() => submitting = true);

    try {
      final user = _auth.currentUser!;
      final urls = images.isNotEmpty ? await _uploadImages() : <String>[];
      await _firestore.collection('project_updates').add({
        'projectId': projectId,
        'managerId': user.uid,
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'type': updateType,
        'imageUrls': urls,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _firestore.collection('projects').doc(projectId).update({
        'lastActivity': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Update submitted')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) return const SizedBox();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF265471), Color(0xFF1e4a63)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.update, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Project Update',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(children: [
                    if (projectId == null)
                      StreamBuilder<QuerySnapshot>(
                        stream: _firestore
                            .collection('projects')
                            .where('assignedManagerIds',
                                arrayContains: user.uid)
                            .snapshots(),
                        builder: (ctx, snap) {
                          if (!snap.hasData)
                            return const CircularProgressIndicator();
                          return DropdownButtonFormField<String>(
                            value: projectId,
                            decoration: const InputDecoration(
                                labelText: 'Project *',
                                border: OutlineInputBorder()),
                            items: snap.data!.docs.map((d) {
                              final m = d.data()! as Map<String, dynamic>;
                              return DropdownMenuItem(
                                  value: d.id,
                                  child: Text(m['name'] ?? 'Unnamed'));
                            }).toList(),
                            onChanged: (v) => setState(() => projectId = v),
                            validator: (v) => v == null ? 'Required' : null,
                          );
                        },
                      ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: updateType,
                      decoration: const InputDecoration(
                          labelText: 'Type *', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(
                            value: 'start', child: Text('Start Day')),
                        DropdownMenuItem(value: 'end', child: Text('End Day')),
                        DropdownMenuItem(
                            value: 'update', child: Text('Progress Update')),
                      ],
                      onChanged: (v) => setState(() => updateType = v!),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Title *', border: OutlineInputBorder()),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                          labelText: 'Description *',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: images.length < 5
                              ? () => _pickImage(ImageSource.camera)
                              : null,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Camera'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: images.length < 5
                              ? () => _pickImage(ImageSource.gallery)
                              : null,
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Gallery'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                        ),
                      ),
                    ]),
                    if (images.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 80,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: images.length,
                          itemBuilder: (ctx, i) => Stack(children: [
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              width: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: FileImage(images[i]),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => setState(() => images.removeAt(i)),
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.close,
                                      size: 14, color: Colors.white),
                                ),
                              ),
                            )
                          ]),
                        ),
                      )
                    ]
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: TextButton(
                    onPressed:
                        submitting ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel')),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF265471)),
                  child: submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Submit'),
                ),
              ),
            ])
          ],
        ),
      ),
    );
  }
}
