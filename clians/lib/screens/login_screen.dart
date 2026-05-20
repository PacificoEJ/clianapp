import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String _selectedRole = 'Student';
  String? _errorMessage;

  // Connection banner state
  bool _checkingConnection = true;
  bool _serverReachable = false;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
    _checkServerConnection();
  }

  /// Ping the API as soon as the login screen opens so the user gets
  /// immediate feedback if the server is unreachable.
  Future<void> _checkServerConnection() async {
    setState(() => _checkingConnection = true);
    final reachable = await _apiService.ping();
    if (mounted) {
      setState(() {
        _serverReachable = reachable;
        _checkingConnection = false;
      });
    }
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_usernameController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Please enter your username and password.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.post('Auth/login', {
        'username': _usernameController.text.trim(),
        'password': _passwordController.text,
      });

      final role = response['role'] as String? ?? '';
      final token = response['token'] as String?;

      if (token == null || token.isEmpty) {
        setState(() => _errorMessage = 'Login failed: no token received from server.');
        return;
      }

      final isITStaff = role == 'ITStaff' || role == 'Admin';

      // Role mismatch guard — mirrors web behaviour
      if (_selectedRole == 'ITStaff' && !isITStaff) {
        setState(() =>
            _errorMessage = 'This account is not an IT Staff account.');
        return;
      }
      if (_selectedRole == 'Student' && isITStaff) {
        setState(() => _errorMessage =
            'This account is not a Student account. Please select IT Staff.');
        return;
      }

      await _apiService.setToken(token);
      await _apiService.setUsername(
          response['username'] as String? ?? _usernameController.text.trim());
      await _apiService.setRole(role);
      if (mounted) {
        Navigator.pushReplacementNamed(
            context, isITStaff ? '/it_dashboard' : '/dashboard');
      }
    } catch (e) {
      // Show the REAL error — don't swallow it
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
          // ── Dark base + radial glow background ────────────────────
          Container(color: C.bg),
          Positioned.fill(
              child: CustomPaint(painter: BgGradientPainter())),

          // ── Scrollable content ────────────────────────────────────
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 32),
                  child: Column(
                    children: [
                      _buildBrand(),
                      const SizedBox(height: 16),

                      // ── Server connection banner ──────────────────
                      _buildConnectionBanner(),
                      const SizedBox(height: 16),

                      _buildCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionBanner() {
    if (_checkingConnection) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: C.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: C.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: C.accent),
            ),
            const SizedBox(width: 10),
            Text('Connecting to server…',
                style: GoogleFonts.sora(fontSize: 12, color: C.text2)),
          ],
        ),
      );
    }

    if (_serverReachable) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: C.green.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: C.green.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                  color: C.green, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text('Server connected  •  ${ApiService.baseUrl}',
                style: GoogleFonts.sora(
                    fontSize: 11,
                    color: C.green,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    // Not reachable
    return GestureDetector(
      onTap: _checkServerConnection,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: C.red.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: C.red.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.wifi_off_rounded,
                    color: C.red, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Cannot reach server at ${ApiService.baseUrl}',
                    style: GoogleFonts.sora(
                        fontSize: 11,
                        color: C.red,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Make sure the API is running and your device\nis on the same Wi-Fi network.  Tap to retry.',
              style: GoogleFonts.sora(fontSize: 10, color: C.text2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrand() {
    return Column(
      children: [
        const Text('🔬', style: TextStyle(fontSize: 44)),
        const SizedBox(height: 10),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [C.accent2, C.teal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Text(
            'C-LIAN',
            style: GoogleFonts.sora(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Computer Laboratory Issue & Notification System',
          textAlign: TextAlign.center,
          style: GoogleFonts.sora(fontSize: 11, color: C.text3),
        ),
      ],
    );
  }

  Widget _buildCard() {
    return Container(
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
          // ── Role tabs ─────────────────────────────────────────────
          _buildRoleTabs(),
          const SizedBox(height: 24),

          // ── Error alert ───────────────────────────────────────────
          if (_errorMessage != null) ...[
            buildAlert(_errorMessage!, isError: true),
            const SizedBox(height: 16),
          ],

          // ── Username field ────────────────────────────────────────
          buildLabel('Username'),
          const SizedBox(height: 6),
          TextField(
            controller: _usernameController,
            style: GoogleFonts.sora(color: C.text, fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'Enter your username',
              prefixIcon:
                  Icon(Icons.person_outline, color: C.text3, size: 18),
            ),
          ),
          const SizedBox(height: 14),

          // ── Password field ────────────────────────────────────────
          buildLabel('Password'),
          const SizedBox(height: 6),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: GoogleFonts.sora(color: C.text, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Enter your password',
              prefixIcon:
                  const Icon(Icons.lock_outline, color: C.text3, size: 18),
              suffixIcon: GestureDetector(
                onTap: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                child: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: C.text3,
                  size: 18,
                ),
              ),
            ),
            onSubmitted: (_) => _login(),
          ),
          const SizedBox(height: 22),

          // ── Login button ──────────────────────────────────────────
          buildPrimaryButton(
            label: _isLoading
                ? 'Logging in...'
                : 'Login as $_selectedRole',
            isLoading: _isLoading,
            onPressed: _login,
          ),
          const SizedBox(height: 16),

          // ── Register / info link ──────────────────────────────────
          if (_selectedRole == 'Student')
            Center(
              child: RichText(
                text: TextSpan(
                  style:
                      GoogleFonts.sora(fontSize: 12, color: C.text3),
                  children: [
                    const TextSpan(text: "Don't have an account? "),
                    WidgetSpan(
                      child: GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, '/register'),
                        child: Text(
                          'Register as Student',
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
            )
          else
            Center(
              child: Text(
                'IT Staff accounts are managed by the administrator.',
                textAlign: TextAlign.center,
                style: GoogleFonts.sora(fontSize: 11, color: C.text3),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRoleTabs() {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: C.bg3,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _roleTab('🎓', 'Student', 'Student'),
          _roleTab('🔧', 'IT Staff', 'ITStaff'),
        ],
      ),
    );
  }

  Widget _roleTab(String icon, String label, String value) {
    final active = _selectedRole == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedRole = value;
          _errorMessage = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: active ? C.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            boxShadow: active
                ? [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 8)
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              '$icon  $label',
              style: GoogleFonts.sora(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: active ? C.text : C.text2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
