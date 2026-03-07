import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/models/user_role.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';
import 'package:dot_app/features/dashboard/data/models/report_models.dart';
import 'package:dot_app/features/dashboard/data/providers/report_provider.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_report_detail.dart';

class DashboardReport extends StatefulWidget {
  const DashboardReport({super.key});

  @override
  State<DashboardReport> createState() => _DashboardReportState();
}

class _DashboardReportState extends State<DashboardReport> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReports();
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 300;
    if (_scrollController.position.pixels >= threshold) {
      context.read<ReportProvider>().loadMore();
    }
  }

  Future<void> _loadReports() async {
    final auth = context.read<AuthProvider>();
    final role = auth.userRole;
    final provider = context.read<ReportProvider>();
    if (role == UserRole.children) {
      await provider.loadSelfChildReport();
      return;
    }
    final roleStr = role == UserRole.therapist ? 'therapist' : 'superuser';
    await provider.loadInitial(role: roleStr, limit: 10);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, ReportProvider>(
      builder: (context, auth, reportProvider, _) {
        final role = auth.userRole;
        final isChild = role == UserRole.children;

        return RefreshIndicator(
          onRefresh: _loadReports,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reports',
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(color: AppTheme.textPrimaryColor),
                  ),
                  const SizedBox(height: 20),
                  if (isChild)
                    _buildChildSelfReport(reportProvider)
                  else
                    _buildSummaryList(reportProvider, role),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildChildSelfReport(ReportProvider provider) {
    if (provider.isDetailLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (provider.detailErrorMessage != null) {
      return _buildError(provider.detailErrorMessage!);
    }
    final detail = provider.selfChildReport;
    if (detail == null) {
      return const Text('No report data available.');
    }

    final stats = Map<String, dynamic>.from((detail['stats'] as Map?) ?? const <String, dynamic>{});
    final total = _toInt(detail['totalActivities'] ?? stats['total']);
    final completed = _toInt(detail['completed'] ?? stats['completed']);
    final inProgress = _toInt(detail['inProgress'] ?? stats['inProgress']);
    final pending = _toInt(detail['pending'] ?? stats['pending']);
    final completionRate = _toInt(detail['completionPercentage'] ?? stats['completionRate']);

    return Card(
      color: const Color(0xFF3B82F6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              (detail['childName'] ?? 'My Report').toString(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'Completion Rate: $completionRate%',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'Total: $total | Completed: $completed | In Progress: $inProgress | Pending: $pending',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryList(ReportProvider provider, UserRole? role) {
    if (provider.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (provider.errorMessage != null) {
      return _buildError(provider.errorMessage!);
    }

    if (provider.reports.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.insert_chart_outlined, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 12),
              Text(
                'No report data available',
                style: TextStyle(color: Colors.grey[600], fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.reports.length + (provider.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= provider.reports.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final report = provider.reports[index];
        return _buildReportCard(
          context: context,
          report: report,
          role: role == UserRole.therapist ? 'therapist' : 'superuser',
        );
      },
    );
  }

  Widget _buildReportCard({
    required BuildContext context,
    required ChildReportSummary report,
    required String role,
  }) {
    final name = report.childName.trim().isEmpty ? 'Unknown' : report.childName.trim();
    final initial = name[0].toUpperCase();
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DashboardReportDetailPage(
              childId: report.childId,
              role: role,
              title: name,
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        color: const Color(0xFF3B82F6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Therapist: ${report.therapistName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Completion: ${report.stats.completionRate}%',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.calendar_month, size: 14, color: Colors.white70),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Last Activity: ${_formatDate(report.lastActivityDate)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Total: ${report.stats.total} | Completed: ${report.stats.completed} | In Progress: ${report.stats.inProgress} | Pending: ${report.stats.pending}',
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 56),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black87),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadReports,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  String _formatDate(DateTime? value) {
    if (value == null) return 'No activity yet';
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}
