import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../services/api_service.dart';
import '../models/issue.dart';
import 'report_issue_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _apiService = ApiService();
  List<Issue> _issues = [];
  List<dynamic> _notifications = [];
  bool _isLoading = true;
  String? _error;
  String _filterStatus = 'All';
  String _username = '';

  int get _unreadCount =>
      _notifications.where((n) => n['isRead'] == false).length;

  static const _statusFilters = ['All', 'Open', 'InProgress', 'Resolved'];

  @override
  void initState() {
    super.initState();
    _checkAuth();
    _loadUsername();
    _loadIssues();
    _loadNotifications();
  }

  /// Redirect to login if JWT is missing or empty
  Future<void> _checkAuth() async {
    final token = await _apiService.getToken();
    if ((token == null || token.isEmpty) && mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  Future<void> _loadNotifications() async {
    try {
      final data = await _apiService.getNotifications();
      if (mounted) setState(() => _notifications = data);
    } catch (_) {
      // Notifications are non-critical; fail silently
    }
  }

  Future<void> _markAllRead() async {
    final unread = _notifications.where((n) => n['isRead'] == false).toList();
    for (final n in unread) {
      try {
        await _apiService.markNotificationRead(n['id'] as int);
      } catch (_) {}
    }
    await _loadNotifications();
  }

  void _showNotificationsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.3,
          maxChildSize: 0.85,
          expand: false,
          builder: (_, controller) => Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: C.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Text('Notifications',
                        style: GoogleFonts.sora(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: C.text)),
                    const Spacer(),
                    if (_unreadCount > 0)
                      GestureDetector(
                        onTap: () async {
                          await _markAllRead();
                          setSheetState(() {});
                        },
                        child: Text('Mark all read',
                            style: GoogleFonts.sora(
                                fontSize: 12,
                                color: C.accent2,
                                fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _notifications.isEmpty
                    ? Center(
                        child: Text('No notifications yet.',
                            style: GoogleFonts.sora(
                                fontSize: 13, color: C.text2)))
                    : ListView.builder(
                        controller: controller,
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: _notifications.length,
                        itemBuilder: (_, i) {
                          final n = _notifications[i];
                          final read = n['isRead'] as bool? ?? false;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: read
                                  ? C.surface
                                  : C.accent.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: read
                                    ? C.border
                                    : C.accent.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  read
                                      ? Icons.notifications_none_rounded
                                      : Icons.notifications_active_rounded,
                                  color: read ? C.text3 : C.accent2,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    n['message'] as String? ?? '',
                                    style: GoogleFonts.sora(
                                        fontSize: 12,
                                        color: read ? C.text2 : C.text,
                                        fontWeight: read
                                            ? FontWeight.w400
                                            : FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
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
      floatingActionButton: _buildFab(),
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
                color: C.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: C.accent.withValues(alpha: 0.3)),
              ),
              child: Text('Student',
                  style: GoogleFonts.sora(
                      fontSize: 10, color: C.accent2)),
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
          onPressed: () {
            _loadIssues();
            _loadNotifications();
          },
        ),
        // Notifications bell with unread badge
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: C.text2),
              tooltip: 'Notifications',
              onPressed: _showNotificationsSheet,
            ),
            if (_unreadCount > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: C.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text('$_unreadCount',
                      style: GoogleFonts.sora(
                          fontSize: 8,
                          color: Colors.white,
                          fontWeight: FontWeight.w700)),
                ),
              ),
          ],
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
          Text('My Issues',
              style: GoogleFonts.sora(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: C.text)),
          const SizedBox(height: 2),
          Text('Track and manage your reported issues.',
              style: GoogleFonts.sora(fontSize: 12, color: C.text2)),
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
              Icons.list_alt_rounded),
          const SizedBox(width: 10),
          _kpiTile('Open', '$open', C.teal,
              Icons.warning_amber_rounded),
          const SizedBox(width: 10),
          _kpiTile('Progress', '$inProg', C.yellow,
              Icons.build_rounded),
          const SizedBox(width: 10),
          _kpiTile('Resolved', '$resolved', C.green,
              Icons.check_circle_outline_rounded),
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
      child: Padding(
        padding: const EdgeInsets.only(top: 0),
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
            const Text('🖥️', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text('No issues found.',
                style:
                    GoogleFonts.sora(fontSize: 15, color: C.text2)),
            const SizedBox(height: 6),
            Text('Tap + to report a new issue.',
                style:
                    GoogleFonts.sora(fontSize: 12, color: C.text3)),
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
            const EdgeInsets.fromLTRB(20, 16, 20, 100),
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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          splashColor: C.accent.withValues(alpha: 0.05),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Computer code + status badge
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
                const SizedBox(height: 8),
                // Footer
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
                      DateFormat('MMM d, y')
                          .format(issue.createdAt),
                      style: GoogleFonts.sora(
                          fontSize: 11, color: C.text3),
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

  Widget _buildFab() {
    return FloatingActionButton.extended(
      backgroundColor: C.accent,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add_rounded),
      label: Text('Report Issue',
          style: GoogleFonts.sora(
              fontSize: 13, fontWeight: FontWeight.w600)),
      onPressed: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const ReportIssueScreen()),
        );
        if (result == true) _loadIssues();
      },
    );
  }
}
