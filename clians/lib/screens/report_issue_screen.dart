import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../services/api_service.dart';

class ReportIssueScreen extends StatefulWidget {
  final String? prefilledPcId;

  const ReportIssueScreen({super.key, this.prefilledPcId});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  final _titleController = TextEditingController();
  final _computerController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _apiService = ApiService();
  bool _isLoading = false;
  bool _isSubmitted = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.prefilledPcId != null) {
      _computerController.text = widget.prefilledPcId!;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _computerController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final computer = _computerController.text.trim();

    if (title.isEmpty || computer.isEmpty) {
      setState(() =>
          _errorMessage = 'Please fill in the required fields (*).');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _apiService.post('Issues', {
        'title': title,
        'description': _descriptionController.text.trim(),
        'computerIdentifier': computer,
      });
      setState(() => _isSubmitted = true);
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) Navigator.pop(context, true);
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
            // ── Page header ─────────────────────────────────────────
            Text('Report Laboratory Issue',
                style: GoogleFonts.sora(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: C.text)),
            const SizedBox(height: 4),
            Text(
                'Describe the problem so IT staff can resolve it quickly.',
                style:
                    GoogleFonts.sora(fontSize: 12, color: C.text2)),
            const SizedBox(height: 24),

            // ── Success card ────────────────────────────────────────
            if (_isSubmitted) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: C.green.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: C.green.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    const Text('✅',
                        style: TextStyle(fontSize: 40)),
                    const SizedBox(height: 12),
                    Text('Issue Reported!',
                        style: GoogleFonts.sora(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: C.green)),
                    const SizedBox(height: 6),
                    Text('Returning to dashboard...',
                        style: GoogleFonts.sora(
                            fontSize: 12, color: C.text2)),
                  ],
                ),
              ),
            ] else ...[
              // ── Form card ───────────────────────────────────────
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
                    // Section title — matches web .form-section h3
                    Text('Issue Details',
                        style: GoogleFonts.sora(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: C.text2)),
                    const SizedBox(height: 8),
                    const Divider(color: C.border, height: 1),
                    const SizedBox(height: 20),

                    // Error alert
                    if (_errorMessage != null) ...[
                      buildAlert(_errorMessage!, isError: true),
                      const SizedBox(height: 16),
                    ],

                    // Computer / Lab *
                    buildLabel('Computer / Lab *'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _computerController,
                      style: GoogleFonts.sora(
                          color: C.text, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'e.g. SLAB1-PC01',
                        prefixIcon: Icon(Icons.computer_rounded,
                            color: C.text3, size: 18),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Issue Title *
                    buildLabel('Issue Title *'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _titleController,
                      style: GoogleFonts.sora(
                          color: C.text, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'e.g. Monitor not turning on',
                        prefixIcon: Icon(Icons.title_rounded,
                            color: C.text3, size: 18),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Description
                    buildLabel('Description'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 4,
                      style: GoogleFonts.sora(
                          color: C.text, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText:
                            'Describe the issue in detail...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      child: buildPrimaryButton(
                        label: _isLoading
                            ? 'Submitting...'
                            : 'Submit Issue',
                        isLoading: _isLoading,
                        onPressed: _submit,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
