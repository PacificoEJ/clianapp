import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../services/api_service.dart';
import '../models/issue.dart';

class ItDashboardScreen extends StatefulWidget {
  const ItDashboardScreen({super.key});

  @override
  State<ItDashboardScreen> createState() => _ItDashboardScreenState();
}

class _ItDashboardScreenState extends State<ItDashboardScreen> {
  final _apiService = ApiService();
  List<Issue> _issues = [];
  bool _isLoading = true;
  String? _error;
  String _filterStatus = 'All';
  String _username = '';

  static const _statusFilters = ['All', 'Open', 'InProgress', 'Resolved'];

  @override
  void initState() {
    super.initState();
    _checkAuth();
    _loadUsername();
    _loadIssues();
  }

  /// Redirect to login if JWT is missing or empty
  Future<void> _checkAuth() async {
    final token = await _apiService.getToken();
    if ((token == null || token.isEmpty) && mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  Future<void> _loadUsername() async {
    final name = await _apiService.getUsername();
    if (mounted) setState(() => _username = name ?? '');
  }

  Future<void> _loadIssues() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final List<dynamic> data = await _apiService.get('Issues');
      setState(
          () => _issues = data.map((e) => Issue.fromJson(e)).toList());
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(int id, String newStatus) async {
    try {
      await _apiService.put('Issues/$id/status', {'status': newStatus});
      _loadIssues();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text('Failed to update: $e',
                  style: GoogleFonts.sora(color: C.text, fontSize: 13)),
          backgroundColor: C.surface,
        ));
      }
    }
  }

  Future<void> _logout() async {
    await _apiService.logout();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  List<Issue> get _filtered => _filterStatus == 'All'
      ? _issues
      : _issues.where((i) => i.status == _filterStatus).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      appBar: _buildAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(),
          _buildKpiBar(),
          _buildFilterBar(),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: C.bg2,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Row(
          children: [
            buildBrandLogo(),
            const SizedBox(width: 10),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: C.teal.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: C.teal.withValues(alpha: 0.3)),
              ),
              child: Text('IT Staff',
                  style: GoogleFonts.sora(
                      fontSize: 10, color: C.teal)),
            ),
            if (_username.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(_username,
                  style: GoogleFonts.sora(
                      fontSize: 11, color: C.text2,
                      fontWeight: FontWeight.w500)),
            ],
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: C.text2),
          tooltip: 'Refresh',
          onPressed: _loadIssues,
        ),
        IconButton(
          icon: const Icon(Icons.person_outline_rounded, color: C.text2),
          tooltip: 'Edit Profile',
          onPressed: () => Navigator.pushNamed(context, '/edit_profile'),
        ),
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: C.text2),
          tooltip: 'Logout',
          onPressed: _logout,
        ),
      ],
    );
  }

  Widget _buildPageHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Manage Issues',
                  style: GoogleFonts.sora(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: C.text)),
              const Spacer(),
              // Live badge — matches web .live-badge
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: C.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: C.green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                          color: C.green,
                          shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 5),
                    Text('Live',
                        style: GoogleFonts.sora(
                            fontSize: 10,
                            color: C.green,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text('Review and update laboratory issue tickets.',
              style:
                  GoogleFonts.sora(fontSize: 12, color: C.text2)),
        ],
      ),
    );
  }

  Widget _buildKpiBar() {
    final open = _issues.where((i) => i.status == 'Open').length;
    final inProg =
        _issues.where((i) => i.status == 'InProgress').length;
    final resolved =
        _issues.where((i) => i.status == 'Resolved').length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          _kpiTile('Total', '${_issues.length}', C.accent,
              Icons.confirmation_number_outlined),
          const SizedBox(width: 10),
          _kpiTile('Open', '$open', C.teal,
              Icons.warning_amber_rounded),
          const SizedBox(width: 10),
          _kpiTile('Progress', '$inProg', C.yellow,
              Icons.build_rounded),
          const SizedBox(width: 10),
          _kpiTile(
              'Resolved', '$resolved', C.green, Icons.check_circle_outline),
        ],
      ),
    );
  }

  Widget _kpiTile(
      String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: C.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.border),
          boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: 0.08),
                blurRadius: 8,
                spreadRadius: -2)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 6),
            Text(value,
                style: GoogleFonts.sora(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: C.text,
                    height: 1)),
            const SizedBox(height: 2),
            Text(label,
                style: GoogleFonts.sora(fontSize: 9, color: C.text3),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        itemCount: _statusFilters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final f = _statusFilters[i];
          final active = _filterStatus == f;
          return GestureDetector(
            onTap: () => setState(() => _filterStatus = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: active
                    ? C.accent.withValues(alpha: 0.15)
                    : C.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: active ? C.accent : C.border),
              ),
              child: Center(
                child: Text(
                  f == 'InProgress' ? 'In Progress' : f,
                  style: GoogleFonts.sora(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? C.accent2 : C.text2,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildList() {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: C.accent));
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded,
                  size: 56, color: C.red),
              const SizedBox(height: 16),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style:
                      GoogleFonts.sora(fontSize: 13, color: C.text2)),
              const SizedBox(height: 20),
              buildSmallButton('Retry', _loadIssues),
            ],
          ),
        ),
      );
    }
    final items = _filtered;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text('No issues found.',
                style:
                    GoogleFonts.sora(fontSize: 15, color: C.text2)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: C.accent,
      backgroundColor: C.surface,
      onRefresh: _loadIssues,
      child: ListView.builder(
        padding:
            const EdgeInsets.fromLTRB(20, 16, 20, 32),
        itemCount: items.length,
        itemBuilder: (_, i) => _buildIssueCard(items[i]),
      ),
    );
  }

  Widget _buildIssueCard(Issue issue) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Computer + status
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: C.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    issue.computerIdentifier,
                    style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: C.accent2),
                  ),
                ),
                const Spacer(),
                _statusBadge(issue.status),
              ],
            ),
            const SizedBox(height: 10),
            // Title
            Text(issue.title,
                style: GoogleFonts.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: C.text)),
            const SizedBox(height: 6),
            // Reporter + date
            Row(
              children: [
                const Icon(Icons.person_outline,
                    size: 12, color: C.text3),
                const SizedBox(width: 4),
                Text(issue.reportedByUsername,
                    style: GoogleFonts.sora(
                        fontSize: 11, color: C.text3)),
                const Spacer(),
                const Icon(Icons.access_time_rounded,
                    size: 12, color: C.text3),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM d, y').format(issue.createdAt),
                  style: GoogleFonts.sora(
                      fontSize: 11, color: C.text3),
                ),
              ],
            ),
            // Action buttons for non-resolved
            if (issue.status != 'Resolved') ...[
              const SizedBox(height: 14),
              const Divider(color: C.border, height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('Update:',
                      style: GoogleFonts.sora(
                          fontSize: 11,
                          color: C.text3,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(width: 10),
                  if (issue.status == 'Open') ...[
                    _actionBtn('🔧  In Progress', C.yellow,
                        () => _confirmUpdate(issue, 'InProgress')),
                    const SizedBox(width: 8),
                  ],
                  _actionBtn('✅  Resolve', C.green,
                      () => _confirmUpdate(issue, 'Resolved')),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(
      String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border:
              Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(label,
            style: GoogleFonts.sora(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color)),
      ),
    );
  }

  Widget _statusBadge(String status) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: statusBg(status),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: statusFg(status).withValues(alpha: 0.3)),
      ),
      child: Text(
        statusLabel(status).toUpperCase(),
        style: GoogleFonts.sora(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: statusFg(status),
            letterSpacing: 0.6),
      ),
    );
  }

  void _confirmUpdate(Issue issue, String newStatus) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: C.bg2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: C.border),
        ),
        title: Text('Confirm Update',
            style: GoogleFonts.sora(
                color: C.text, fontWeight: FontWeight.w700)),
        content: Text(
          'Mark "${issue.title}" as ${statusLabel(newStatus)}?',
          style: GoogleFonts.sora(
              fontSize: 13, color: C.text2),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style:
                    GoogleFonts.sora(color: C.text3)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: statusFg(newStatus),
              foregroundColor: C.bg,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(context);
              _updateStatus(issue.id, newStatus);
            },
            child: Text('Confirm',
                style: GoogleFonts.sora(
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
