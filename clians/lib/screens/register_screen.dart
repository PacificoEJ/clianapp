import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  String? _successMessage;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_usernameController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await _apiService.post('Auth/register', {
        'username': _usernameController.text.trim(),
        'password': _passwordController.text,
        'role': 'Student',
      });
      if (mounted) {
        setState(() =>
            _successMessage = 'Registration successful. Redirecting to login...');
        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      // Show the REAL error from the server
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() => _errorMessage = msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(color: C.bg),
          Positioned.fill(
              child: CustomPaint(painter: BgGradientPainter())),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 32),
                child: Column(
                  children: [
                    // ── Top bar with back button + brand ──────────────
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: C.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: C.border),
                            ),
                            child: const Icon(Icons.arrow_back_ios_new,
                                color: C.text2, size: 16),
                          ),
                        ),
                        const Spacer(),
                        buildBrandLogo(fontSize: 18),
                        const Spacer(),
                        const SizedBox(width: 40),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // ── Card ──────────────────────────────────────────
                    Container(
                      constraints: const BoxConstraints(maxWidth: 440),
                      decoration: BoxDecoration(
                        color: C.bg2,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: C.border),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.5),
                              blurRadius: 40,
                              offset: const Offset(0, 12)),
                          BoxShadow(
                              color: C.accent.withValues(alpha: 0.08),
                              blurRadius: 24,
                              spreadRadius: -4),
                        ],
                      ),
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Create Account',
                              style: GoogleFonts.sora(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: C.text)),
                          const SizedBox(height: 4),
                          Text('Register as Student',
                              style: GoogleFonts.sora(
                                  fontSize: 12, color: C.text3)),
                          const SizedBox(height: 24),

                          if (_errorMessage != null) ...[
                            buildAlert(_errorMessage!, isError: true),
                            const SizedBox(height: 16),
                          ],
                          if (_successMessage != null) ...[
                            buildAlert(_successMessage!, isError: false),
                            const SizedBox(height: 16),
                          ],

                          buildLabel('Username'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _usernameController,
                            style: GoogleFonts.sora(
                                color: C.text, fontSize: 14),
                            decoration: const InputDecoration(
                              hintText: 'Choose a username',
                              prefixIcon: Icon(Icons.person_outline,
                                  color: C.text3, size: 18),
                            ),
                          ),
                          const SizedBox(height: 14),

                          buildLabel('Password'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: GoogleFonts.sora(
                                color: C.text, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Choose a password',
                              prefixIcon: const Icon(Icons.lock_outline,
                                  color: C.text3, size: 18),
                              suffixIcon: GestureDetector(
                                onTap: () => setState(() =>
                                    _obscurePassword = !_obscurePassword),
                                child: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: C.text3,
                                  size: 18,
                                ),
                              ),
                            ),
                            onSubmitted: (_) => _register(),
                          ),
                          const SizedBox(height: 22),

                          buildPrimaryButton(
                            label: _isLoading ? 'Registering...' : 'Register',
                            isLoading: _isLoading,
                            onPressed: _register,
                          ),
                          const SizedBox(height: 16),

                          Center(
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.sora(
                                    fontSize: 12, color: C.text3),
                                children: [
                                  const TextSpan(
                                      text: 'Already have an account? '),
                                  WidgetSpan(
                                    child: GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      child: Text(
                                        'Login',
                                        style: GoogleFonts.sora(
                                            fontSize: 12,
                                            color: C.accent2,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
