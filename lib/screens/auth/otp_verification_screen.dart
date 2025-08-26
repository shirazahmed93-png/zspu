import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zspu/widgets/brand_app_bar.dart';

class OTPVerificationScreen extends StatefulWidget {
  final String verificationId;
  final Future<void> Function(User?) onVerificationCompleted;

  const OTPVerificationScreen({
    super.key,
    required this.verificationId,
    required this.onVerificationCompleted,
  });

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen>
    with TickerProviderStateMixin {
  final otpController = TextEditingController();
  bool loading = false;
  String? errorMsg;
  Timer? _timer;
  int _start = 60;
  bool canResend = false;

  late AnimationController _footerController;
  late Animation<double> _footerFade;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _footerController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..forward();
    _footerFade =
        CurvedAnimation(parent: _footerController, curve: Curves.easeIn);
  }

  void _startTimer() {
    _start = 60;
    canResend = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_start == 0) {
        setState(() => canResend = true);
        t.cancel();
      } else {
        setState(() => _start--);
      }
    });
  }

  @override
  void dispose() {
    otpController.dispose();
    _timer?.cancel();
    _footerController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    setState(() {
      loading = true;
      errorMsg = null;
    });
    try {
      final cred = PhoneAuthProvider.credential(
          verificationId: widget.verificationId,
          smsCode: otpController.text.trim());
      final uc = await FirebaseAuth.instance.signInWithCredential(cred);
      await widget.onVerificationCompleted(uc.user);
    } on FirebaseAuthException catch (e) {
      setState(() {
        loading = false;
        errorMsg = e.message ?? 'Invalid OTP.';
      });
    } catch (_) {
      setState(() {
        loading = false;
        errorMsg = 'Verification failed.';
      });
    }
  }

  Future<void> _resendOtp() async {
    if (!canResend) return;
    setState(() {
      loading = true;
      errorMsg = null;
      canResend = false;
      _start = 60;
    });
    _startTimer();
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: FirebaseAuth.instance.currentUser?.phoneNumber ?? '',
        verificationCompleted: (cred) async {
          final uc = await FirebaseAuth.instance.signInWithCredential(cred);
          await widget.onVerificationCompleted(uc.user);
        },
        verificationFailed: (e) => setState(() {
          loading = false;
          errorMsg = e.message;
        }),
        codeSent: (id, _) {
          setState(() {
            loading = false;
            errorMsg = 'OTP resent successfully.';
          });
        },
        codeAutoRetrievalTimeout: (id) {},
      );
    } catch (_) {
      setState(() {
        loading = false;
        errorMsg = 'Resend failed.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BrandAppBar(pageName: 'Verify OTP'),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 38),
            Center(child: Image.asset('assets/logo.png', height: 78)),
            const SizedBox(height: 24),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text('Enter the 6-digit code sent to your phone',
                        style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 24),
                    TextField(
                      controller: otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                          border: OutlineInputBorder(), labelText: 'OTP Code'),
                    ),
                    if (errorMsg != null) ...[
                      const SizedBox(height: 12),
                      Text(errorMsg!, style: const TextStyle(color: Colors.red))
                    ],
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: loading ? null : _verifyOtp,
                      style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: Colors.teal.shade700),
                      child: loading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('Verify'),
                    ),
                    const SizedBox(height: 24),
                    TextButton(
                        onPressed: loading || !canResend ? null : _resendOtp,
                        child: Text(
                            canResend
                                ? 'Resend Code'
                                : 'Resend Code ($_start s)',
                            style: TextStyle(
                                color: canResend ? Colors.teal : Colors.grey))),
                  ],
                ),
              ),
            ),
            FadeTransition(
              opacity: _footerFade,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text('ZS Construction',
                    style: TextStyle(
                        fontSize: 28,
                        color: Colors.teal.shade700,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
