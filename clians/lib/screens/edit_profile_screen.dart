import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../services/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _apiService = ApiService();
  final _newUsernameController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  String _currentUsername = '';
  bool _isLoading = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  String? _errorMessage;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _loadCurrentUsername();
  }

  @override
  void dispose() {
    _newUsernameController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUsername() async {
    final name = await _apiService.getUsername();
    if (mounted) setState(() => _currentUsername = name ?? 'User');
  }

  Future<void> _save() async {
    final newUsername = _newUsernameController.text.trim();
    final currentPassword = _currentPasswordController.text;
    final newPassword = _newPasswordController.text;

    // Validation — mirrors web EditProfile.razor logic
    if (newUsername.isEmpty && newPassword.isEmpty) {
      setState(() => _errorMessage =
          'Please provide a new username or a new password to update.');
      return;
    }
    if (newPassword.isNotEmpty && currentPassword.isEmpty) {
      setState(() => _errorMessage =
          'Please enter your current password to set a new one.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await _apiService.updateProfile(
        newUsername: newUsername.isNotEmpty ? newUsername : null,
        currentPassword: currentPassword.isNotEmpty ? currentPassword : null,
        newPassword: newPassword.isNotEmpty ? newPassword : null,
      );

      // Persist updated username locally
      if (newUsername.isNotEmpty) {
        await _apiService.setUsername(newUsername);
        if (mounted) setState(() => _currentUsername = newUsername);
      }

      _newUsernameController.clear();
      _currentPasswordController.clear();
      _newPasswordController.clear();

      if (mounted) {
        setState(
            () => _successMessage = 'Profile updated successfully!');
      }
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (mounted) setState(() => _errorMessage = msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.bg2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: C.text2, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: buildBrandLogo(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Page header ────────────────────────────────────────
            Text('Edit Profile',
                style: GoogleFonts.sora(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: C.text)),
            const SizedBox(height: 4),
            Text('Update your username or password.',
                style: GoogleFonts.sora(fontSize: 12, color: C.text2)),
            const SizedBox(height: 20),

            // ── Current user info card ─────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: C.accent.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: C.accent.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: C.accent.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: C.accent2, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Logged in as',
                          style: GoogleFonts.sora(
                              fontSize: 11, color: C.text3)),
                      Text(_currentUsername,
                          style: GoogleFonts.sora(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: C.accent2)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Form card ─────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: C.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: C.border),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Alerts
                  if (_errorMessage != null) ...[
                    buildAlert(_errorMessage!, isError: true),
                    const SizedBox(height: 16),
                  ],
                  if (_successMessage != null) ...[
                    buildAlert(_successMessage!, isError: false),
                    const SizedBox(height: 16),
                  ],

                  // ── Username section ───────────────────────────
                  Text('Change Username',
                      style: GoogleFonts.sora(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: C.text2)),
                  const SizedBox(height: 8),
                  const Divider(color: C.border, height: 1),
                  const SizedBox(height: 16),

                  buildLabel('New Username'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _newUsernameController,
                    style:
                        GoogleFonts.sora(color: C.text, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: _currentUsername,
                      prefixIcon: const Icon(Icons.person_outline,
                          color: C.text3, size: 18),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Password section ───────────────────────────
                  Text('Change Password',
                      style: GoogleFonts.sora(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: C.text2)),
                  const SizedBox(height: 8),
                  const Divider(color: C.border, height: 1),
                  const SizedBox(height: 16),

                  buildLabel('Current Password'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _currentPasswordController,
                    obscureText: _obscureCurrent,
                    style:
                        GoogleFonts.sora(color: C.text, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Required to change password',
                      prefixIcon: const Icon(Icons.lock_outline,
                          color: C.text3, size: 18),
                      suffixIcon: GestureDetector(
                        onTap: () => setState(
                            () => _obscureCurrent = !_obscureCurrent),
                        child: Icon(
                          _obscureCurrent
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: C.text3,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  buildLabel('New Password'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _newPasswordController,
                    obscureText: _obscureNew,
                    style:
                        GoogleFonts.sora(color: C.text, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Leave blank to keep current',
                      prefixIcon: const Icon(Icons.lock_reset_outlined,
                          color: C.text3, size: 18),
                      suffixIcon: GestureDetector(
                        onTap: () => setState(
                            () => _obscureNew = !_obscureNew),
                        child: Icon(
                          _obscureNew
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: C.text3,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Save button ────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: buildPrimaryButton(
                      label: _isLoading ? 'Saving...' : 'Save Changes',
                      isLoading: _isLoading,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
