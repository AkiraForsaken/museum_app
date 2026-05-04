import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/primary_button.dart'; // adjust path as needed
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Auth logic ─────────────────────────────────────────────────────────────
  //
  // Replace the body of this method with your real auth call.
  // See the AUTHENTICATION GUIDE at the bottom of this file.
  //
  Future<void> _openForgotPasswordDialog() async {
    final controller = TextEditingController(
      text: _emailController.text.trim(),
    );
    final formKey = GlobalKey<FormState>();
    bool sending = false;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Reset password'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Enter the email tied to your account. We'll send a reset link there.",
                      style: TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: controller,
                      autofocus: true,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final v = (value ?? '').trim();
                        if (v.isEmpty) return 'Email is required';
                        if (!v.contains('@')) return 'Enter a valid email';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: sending
                      ? null
                      : () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: sending
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          setState(() => sending = true);
                          try {
                            await AuthService.sendPasswordReset(
                              controller.text.trim(),
                            );
                            if (!dialogContext.mounted) return;
                            Navigator.of(dialogContext).pop(true);
                          } on FirebaseAuthException catch (e) {
                            if (!dialogContext.mounted) return;
                            setState(() => sending = false);
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Error: ${e.message ?? e.code}',
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!dialogContext.mounted) return;
                            setState(() => sending = false);
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                                duration: const Duration(seconds: 6),
                              ),
                            );
                          }
                        },
                  child: sending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Send reset link'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted) return;
    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reset link sent — check your email')),
      );
    }
  }

  Future<void> _signIn() async {
    // Validate all form fields before doing anything.
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await AuthService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Museum icon badge ──────────────────────────────────
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A56F0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.science_rounded, // microscope-style icon
                    color: Colors.white,
                    size: 28,
                  ),
                ),

                const SizedBox(height: 28),

                // ── Headline ───────────────────────────────────────────
                const Text(
                  'Continue Your\nDiscovery',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    color: Color(0xFF0D0D0D),
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Sign in to access your curated collections\nand gallery insights.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF6B7280),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 36),

                // ── Email field ────────────────────────────────────────
                _FieldLabel('EMAIL ADDRESS'),
                const SizedBox(height: 8),
                _AuthTextField(
                  controller: _emailController,
                  hintText: 'curator@museum.org',
                  prefixIcon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!v.contains('@')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // ── Password label + forgot ────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _FieldLabel('PASSWORD'),
                    GestureDetector(
                      onTap: () => _openForgotPasswordDialog(),
                      child: const Text(
                        'FORGOT PASSWORD?',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A56F0),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _AuthTextField(
                  controller: _passwordController,
                  hintText: '••••••••',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: const Color(0xFFAAAAAA),
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password is required';
                    if (v.length < 6) return 'At least 6 characters';
                    return null;
                  },
                ),

                const SizedBox(height: 28),

                // ── Sign In button ─────────────────────────────────────
                PrimaryButton(
                  label: 'Sign In',
                  isLoading: _isLoading,
                  onPressed: _signIn,
                ),

                const SizedBox(height: 28),

                // ── Divider ────────────────────────────────────────────
                Row(
                  children: const [
                    Expanded(child: Divider(color: Color(0xFFD1D5DB))),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'OR',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: Color(0xFFD1D5DB))),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Register button ────────────────────────────────────
                PrimaryButton(
                  label: 'Create an Account',
                  onPressed: () => context.push('/register'),
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0D0D0D),
                ),

                const SizedBox(height: 32),

                // ── Footer ─────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'NEW TO THE MUSEUM? ',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9CA3AF),
                        letterSpacing: 0.5,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/register'),
                      child: const Text(
                        'REQUEST MEMBERSHIP',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A56F0),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared field label ────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
        color: Color(0xFF374151),
      ),
    );
  }
}

// ── Shared text field ─────────────────────────────────────────────────────────

class _AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const _AuthTextField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 15, color: Color(0xFF0D0D0D)),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFFBBBBBB)),
        prefixIcon: Icon(prefixIcon, color: const Color(0xFFAAAAAA), size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: const BorderSide(color: Color(0xFF1A56F0), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// AUTHENTICATION GUIDE
// ══════════════════════════════════════════════════════════════════════════════
//
// For a university demo the simplest real auth approach is Firebase Auth.
// It gives you email/password sign-in with zero backend code.
//
// STEP 1 — Add the package:
//   In pubspec.yaml:
//     dependencies:
//       firebase_core: ^3.0.0
//       firebase_auth: ^5.0.0
//
//   Then: flutter pub get
//
// STEP 2 — Set up Firebase project:
//   • Go to console.firebase.google.com → create project
//   • Enable Authentication → Email/Password sign-in
//   • Run: flutterfire configure   (installs google-services.json automatically)
//
// STEP 3 — Initialise in main.dart:
//   void main() async {
//     WidgetsFlutterBinding.ensureInitialized();
//     await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//     runApp(const MyApp());
//   }
//
// STEP 4 — Create an AuthService class:
//
//   import 'package:firebase_auth/firebase_auth.dart';
//
//   class AuthService {
//     static final _auth = FirebaseAuth.instance;
//
//     static Future<UserCredential> signIn(
//         {required String email, required String password}) =>
//         _auth.signInWithEmailAndPassword(email: email, password: password);
//
//     static Future<UserCredential> register(
//         {required String email, required String password}) =>
//         _auth.createUserWithEmailAndPassword(email: email, password: password);
//
//     static Future<void> signOut() => _auth.signOut();
//
//     static User? get currentUser => _auth.currentUser;
//
//     // Stream that emits whenever auth state changes (login / logout).
//     static Stream<User?> get authStateChanges => _auth.authStateChanges();
//   }
//
// STEP 5 — Replace the stub in _signIn() above with:
//   await AuthService.signIn(
//     email: _emailController.text.trim(),
//     password: _passwordController.text,
//   );
//
// STEP 6 — Guard routes so unauthenticated users can't reach the main app:
//   In app_router.dart, add a redirect to GoRouter:
//
//   redirect: (context, state) {
//     final loggedIn = AuthService.currentUser != null;
//     final onAuth = state.matchedLocation == '/login' ||
//                    state.matchedLocation == '/register';
//     if (!loggedIn && !onAuth) return '/login';
//     if (loggedIn && onAuth) return '/selection';
//     return null; // no redirect needed
//   },
//
// ══════════════════════════════════════════════════════════════════════════════
