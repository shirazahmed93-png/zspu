// lib/screens/auth/main_login_screen.dart

// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/brand_app_bar.dart';
import 'otp_verification_screen.dart';

class MainLoginScreen extends StatefulWidget {
  const MainLoginScreen({super.key});

  @override
  State<MainLoginScreen> createState() => _MainLoginScreenState();
}

class _MainLoginScreenState extends State<MainLoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController phoneController = TextEditingController();

  bool loading = false;
  String? errorMsg;
  String? status;
  bool isPending = false;

  late AnimationController _logoController;
  late Animation<double> _logoScale;

  late AnimationController _footerController;
  late Animation<double> _footerFade;

  final Color teal = const Color(0xFF008080);
  final Color primaryBlue = const Color(0xFF265471);

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _logoScale = Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoController, curve: Curves.elasticOut));

    _footerController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _footerFade = Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _footerController, curve: Curves.easeIn));

    // Start animations
    _startAnimations();

    // Listen to auth state changes - auto sync & navigate
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _syncUserAndNavigate(user, 'auto');
      }
    });
  }

  Future<void> _startAnimations() async {
    await _logoController.forward();
    await _footerController.forward();
  }

  @override
  void dispose() {
    phoneController.dispose();
    _logoController.dispose();
    _footerController.dispose();
    super.dispose();
  }

  Future<void> signInWithGoogle() async {
    setState(() {
      loading = true;
      errorMsg = null;
      status = null;
      isPending = false;
    });

    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => loading = false); // User cancelled
        return;
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken, idToken: googleAuth.idToken);
      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      if (userCredential.user != null) {
        await _syncUserAndNavigate(userCredential.user!, 'google');
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMsg = e.message;
        loading = false;
      });
    } catch (e) {
      setState(() {
        errorMsg = 'Unexpected error during Google sign-in';
        loading = false;
      });
    }
  }

  Future<void> startPhoneAuth() async {
    final phone = phoneController.text.trim();
    if (phone.length != 10) {
      setState(() {
        errorMsg = 'Please enter a valid 10-digit phone number';
      });
      return;
    }

    setState(() {
      loading = true;
      errorMsg = null;
      status = null;
      isPending = false;
    });

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: '+91$phone',
      verificationCompleted: (PhoneAuthCredential authCredential) async {
        try {
          final userCredential =
              await FirebaseAuth.instance.signInWithCredential(authCredential);
          if (userCredential.user != null) {
            await _syncUserAndNavigate(userCredential.user!, 'phone');
          }
        } catch (e) {
          setState(() {
            errorMsg = 'Error signing in with phone auth.';
            loading = false;
          });
        }
      },
      verificationFailed: (FirebaseAuthException error) {
        setState(() {
          errorMsg = error.message;
          loading = false;
        });
      },
      codeSent: (String verificationId, int? resendToken) {
        setState(() {
          loading = false;
        });
        Navigator.of(context)
            .push(MaterialPageRoute(
                builder: (context) => OTPVerificationScreen(
                      verificationId: verificationId,
                      onVerificationCompleted: (User? user) async {
                        if (user != null) {
                          await _syncUserAndNavigate(user, 'phone');
                        }
                      },
                    )))
            .then((_) {
          // Clear phone input on return in case of cancel
          phoneController.clear();
        });
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  // Sync user info and check approval status
  Future<void> _syncUserAndNavigate(User user, String loginMethod) async {
    try {
      final docRef =
          FirebaseFirestore.instance.collection('users').doc(user.uid);
      final snapshot = await docRef.get();
      final now = FieldValue.serverTimestamp();

      if (!snapshot.exists) {
        // Create new user doc
        await docRef.set({
          'uid': user.uid,
          'displayName': user.displayName ?? '',
          'email': user.email ?? '',
          'mobile': user.phoneNumber ?? '',
          'role': 'pending',
          'approved': false,
          'signin_method': loginMethod,
          'createdAt': now,
          'updatedAt': now,
        });

        setState(() {
          status = 'Account created. Please wait for administrator approval.';
          isPending = true;
          loading = false;
        });
        return;
      }

      // Update existing user details (except role, approved)
      await docRef.update({
        'displayName':
            user.displayName ?? snapshot.data()?['displayName'] ?? '',
        'email': user.email ?? snapshot.data()?['email'] ?? '',
        'mobile': user.phoneNumber ?? snapshot.data()?['mobile'] ?? '',
        'signin_method': loginMethod,
        'updatedAt': now,
      });

      final data = snapshot.data();

      final bool approved = data?['approved'] ?? false;

      if (approved) {
        setState(() {
          loading = false;
          status = null;
          errorMsg = null;
          isPending = false;
        });
        // Small delay to allow UI update
        await Future.delayed(const Duration(milliseconds: 250));
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        setState(() {
          status = 'Your account is pending approval. Please contact admin.';
          isPending = true;
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMsg = 'Error syncing user information: $e';
        loading = false;
      });
    }
  }

  Widget _buildStatusWidget() {
    if (errorMsg != null) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red.shade400),
        ),
        child: Text(
          errorMsg ?? '',
          style:
              const TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      );
    }
    if (status != null) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isPending ? Colors.orange.shade100 : Colors.green.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color:
                  isPending ? Colors.orange.shade400 : Colors.green.shade400),
        ),
        child: Text(
          status ?? '',
          style: TextStyle(
              color: isPending ? Colors.orange.shade900 : Colors.green.shade900,
              fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _logoScale,
                child: Image.asset('assets/logo.png', height: 80),
              ),
              const SizedBox(height: 24),
              Text(
                'ZS Construction',
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: primaryBlue),
              ),
              const SizedBox(height: 8),
              Text(
                'Building Trust, Delivering Excellence',
                style: TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    color: teal.withOpacity(0.75)),
              ),
              const SizedBox(height: 32),
              _buildStatusWidget(),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: 'Phone Number (India only)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  counterText: '',
                ),
                style: const TextStyle(fontSize: 18),
                enabled: !loading,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: loading ? null : startPhoneAuth,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: teal,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(32)),
                  ),
                  child: loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white))
                      : const Text(
                          'Send OTP',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'OR',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryBlue.withOpacity(0.75)),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: loading ? null : signInWithGoogle,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: teal.withOpacity(0.7)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(32)),
                    backgroundColor: Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/google_logo.png', height: 24),
                      const SizedBox(width: 12),
                      const Text(
                        'Login with Google',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              FadeTransition(
                opacity: _footerFade,
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                        fontSize: 14,
                        color: teal,
                        fontStyle: FontStyle.italic,
                        letterSpacing: 0.5),
                    children: const [
                      TextSpan(text: 'Made with '),
                      WidgetSpan(
                        child: Icon(
                          Icons.favorite,
                          size: 18,
                          color: Colors.red,
                        ),
                      ),
                      TextSpan(text: ' from ZS Construction'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '© 2025 ZS Construction',
                style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
