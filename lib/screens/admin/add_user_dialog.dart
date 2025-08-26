import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddUserDialog extends StatefulWidget {
  const AddUserDialog({super.key});

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameCtl = TextEditingController();
  final TextEditingController _emailCtl = TextEditingController();
  final TextEditingController _phoneCtl = TextEditingController();

  String? _role;
  String? _signinMethod;

  int _currentStep = 0;
  bool _isLoading = false;
  final Color primaryColor = const Color(0xFF265471);

  @override
  void dispose() {
    _nameCtl.dispose();
    _emailCtl.dispose();
    _phoneCtl.dispose();
    super.dispose();
  }

  String? _validateName(String? val) {
    if (val == null || val.trim().isEmpty) return 'Name is required';
    return null;
  }

  String? _validateEmail(String? val) {
    if (val == null || val.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(val)) return 'Enter valid email';
    return null;
  }

  String? _validateRole(String? val) {
    if (val == null) return 'Role is required';
    return null;
  }

  String? _validateSigninMethod(String? val) {
    if (val == null) return 'Sign-in method is required';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final name = _nameCtl.text.trim();
    final email = _emailCtl.text.trim().toLowerCase();
    final phone = _phoneCtl.text.trim();

    try {
      final existingUsers = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .get();

      if (existingUsers.docs.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User with this email already exists')),
        );
        setState(() => _isLoading = false);
        return;
      }

      await FirebaseFirestore.instance.collection('users').add({
        'displayName': name,
        'email': email,
        'phone': phone.isNotEmpty ? phone : null,
        'role': _role,
        'approved': false,
        'signin_method': _signinMethod,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User added successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add user: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onNext() {
    if (_formKey.currentState != null && !_formKey.currentState!.validate()) {
      return;
    }
    if (_currentStep < 3) {
      setState(() => _currentStep++);
    } else {
      _submit();
    }
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return TextFormField(
          controller: _nameCtl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            border: OutlineInputBorder(),
          ),
          validator: _validateName,
        );
      case 1:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _emailCtl,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtl,
              decoration: const InputDecoration(
                labelText: 'Phone Number (Optional)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        );
      case 2:
        return DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Role',
            border: OutlineInputBorder(),
          ),
          initialValue: _role,
          validator: _validateRole,
          items: const [
            DropdownMenuItem(value: 'client', child: Text('Client')),
            DropdownMenuItem(value: 'manager', child: Text('Manager')),
            DropdownMenuItem(value: 'admin', child: Text('Administrator')),
          ],
          onChanged: (val) => setState(() => _role = val),
        );
      case 3:
        return DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Sign-in Method',
            border: OutlineInputBorder(),
          ),
          initialValue: _signinMethod,
          validator: _validateSigninMethod,
          items: const [
            DropdownMenuItem(value: 'google', child: Text('Google Sign-In')),
            DropdownMenuItem(value: 'phone', child: Text('Phone Sign-In')),
          ],
          onChanged: (val) => setState(() => _signinMethod = val),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Image.asset('assets/logo.png',
                height: 32, width: 32, fit: BoxFit.contain),
            const SizedBox(width: 12),
            Text(
              _currentStep == 3 ? 'Finish' : 'Step ${_currentStep + 1} of 4',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: primaryColor,
              ),
            ),
          ],
        ),
        content: _buildStepContent(),
        actions: [
          if (_currentStep > 0)
            TextButton(
              onPressed: () => setState(() => _currentStep--),
              child: const Text('Back'),
            ),
          TextButton(
            onPressed: _isLoading ? null : _onNext,
            style: TextButton.styleFrom(
              backgroundColor: _isLoading ? Colors.grey : primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : Text(
                    _currentStep == 3 ? 'Add User' : 'Next',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
          ),
        ],
      ),
    );
  }
}
