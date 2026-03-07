import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/models/user_role.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';
import 'package:dot_app/features/dashboard/data/models/child_alert_model.dart';
import 'package:dot_app/features/dashboard/data/models/overdue_alert_model.dart';
import 'package:dot_app/features/dashboard/data/providers/alert_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/child_activity_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/dashboard_navigation_provider.dart';

class DashboardAlerts extends StatefulWidget {
  const DashboardAlerts({super.key});

  @override
  State<DashboardAlerts> createState() => _DashboardAlertsState();
}

class _DashboardAlertsState extends State<DashboardAlerts> {
  static const int _childAlertsTabIndex = 3;
  late final ScrollController _scrollController;
  DashboardNavigationProvider? _navigationProvider;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _navigationProvider = context.read<DashboardNavigationProvider>();
    _navigationProvider?.addListener(_onNavigationChanged);
    _onNavigationChanged();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAlerts();
      final role = context.read<AuthProvider>().userRole;
      if (role == UserRole.children) {
        context.read<ChildActivityProvider>().loadChildActivities();
      }
    });
  }

  @override
  void dispose() {
    _navigationProvider?.removeListener(_onNavigationChanged);
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onNavigationChanged() {
    if (!mounted) return;

    final role = context.read<AuthProvider>().userRole;
    final selectedIndex = _navigationProvider?.selectedIndex ?? -1;
    if (role == UserRole.children && selectedIndex == _childAlertsTabIndex) {
      context.read<ChildActivityProvider>().loadChildActivities(
            forceRefresh: true,
          );
    }
  }

  void _onScroll() {
    final role = context.read<AuthProvider>().userRole;
    if (role == UserRole.children) return;

    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 280;
    if (_scrollController.position.pixels >= threshold) {
      context.read<AlertProvider>().loadMore();
    }
  }

  Future<void> _loadAlerts({bool refresh = false}) async {
    final auth = context.read<AuthProvider>();
    final provider = context.read<AlertProvider>();
    final role = auth.userRole;

    if (role == UserRole.superAdmin) {
      provider.setRole('superuser');
      await provider.loadAlerts(refresh: true);
      return;
    }
    if (role == UserRole.therapist) {
      provider.setRole('therapist');
      await provider.loadAlerts(refresh: true);
      return;
    }

    if (role == UserRole.children) {
      await context.read<ChildActivityProvider>().loadChildActivities(
            forceRefresh: refresh,
          );
      return;
    }

    provider.clearUnsupportedRole();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 640;
    final auth = context.watch<AuthProvider>();
    final role = auth.userRole;
    final isChildRole = role == UserRole.children;
    final isAuthorizedRole = role == UserRole.superAdmin || role == UserRole.therapist || isChildRole;

    if (!isAuthorizedRole) {
      return ListView(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        children: [
          _buildHeader(context),
          const SizedBox(height: 20),
          _buildUnavailableState(),
        ],
      );
    }

    if (isChildRole) {
      return Consumer<ChildActivityProvider>(
        builder: (context, childProvider, _) {
          final alerts = childProvider.derivedAlerts;
          return RefreshIndicator(
            onRefresh: () => _loadAlerts(refresh: true),
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(isMobile ? 12 : 20),
              itemCount: _childItemCount(childProvider, alerts),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildHeader(
                    context,
                    subtitle: 'You have ${alerts.length} alert${alerts.length == 1 ? '' : 's'}.',
                  );
                }

                final contentIndex = index - 1;

                if (childProvider.isLoading && alerts.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (childProvider.error != null && alerts.isEmpty) {
                  return _buildErrorState(childProvider.error!);
                }

                if (alerts.isEmpty) {
                  return _buildChildEmptyState();
                }

                return _buildChildAlertCard(alerts[contentIndex]);
              },
            ),
          );
        },
      );
    }

    return Consumer<AlertProvider>(
      builder: (context, alertProvider, _) {
        return RefreshIndicator(
          onRefresh: () => _loadAlerts(refresh: true),
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(isMobile ? 12 : 20),
            itemCount: _itemCount(alertProvider),
            itemBuilder: (context, index) {
              if (index == 0) return _buildHeader(context);

              final contentIndex = index - 1;

              if (alertProvider.isLoading && alertProvider.alerts.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (alertProvider.error != null && alertProvider.alerts.isEmpty) {
                return _buildErrorState(alertProvider.error!);
              }

              if (alertProvider.alerts.isEmpty) {
                return _buildEmptyState();
              }

              if (contentIndex < alertProvider.alerts.length) {
                return _buildAlertCard(alertProvider.alerts[contentIndex]);
              }

              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              );
            },
          ),
        );
      },
    );
  }

  int _itemCount(AlertProvider provider) {
    var count = 1; // Header

    if (provider.isLoading && provider.alerts.isEmpty) return count + 1;
    if (provider.error != null && provider.alerts.isEmpty) return count + 1;
    if (provider.alerts.isEmpty) return count + 1;

    count += provider.alerts.length;
    if (provider.isLoading && provider.alerts.isNotEmpty) count += 1;
    return count;
  }

  int _childItemCount(
    ChildActivityProvider provider,
    List<ChildAlertModel> alerts,
  ) {
    var count = 1; // Header
    if (provider.isLoading && alerts.isEmpty) return count + 1;
    if (provider.error != null && alerts.isEmpty) return count + 1;
    if (alerts.isEmpty) return count + 1;
    count += alerts.length;
    return count;
  }

  Widget _buildHeader(BuildContext context, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Alerts',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle ?? 'Overdue activity alerts for children',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildChildAlertCard(ChildAlertModel alert) {
    final isOverdue = alert.type == ChildAlertType.overdue;
    final title = alert.title.trim().isEmpty ? 'Activity Alert' : alert.title;
    final message = alert.message;
    final chipColor =
        isOverdue ? const Color(0xFFDC2626) : const Color(0xFF2563EB);
    final icon = isOverdue ? Icons.warning_amber_rounded : Icons.assignment;
    final typeLabel = isOverdue ? 'Overdue' : 'New';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: chipColor.withValues(alpha: 0.12),
          child: Icon(icon, color: chipColor),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: chipColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  typeLabel,
                  style: TextStyle(
                    color: chipColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatDate(alert.timestamp),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlertCard(OverdueAlertModel alert) {
    final childName = alert.childName.trim().isEmpty ? 'Unknown Child' : alert.childName.trim();
    final activityName = alert.activityName.trim().isEmpty ? 'Unknown Activity' : alert.activityName.trim();
    final completionStatus = alert.completionStatus.trim().isEmpty ? 'pending' : alert.completionStatus.trim();
    final overdueDays = alert.daysOverdue < 0 ? 0 : alert.daysOverdue;
    final childInitial = childName[0].toUpperCase();

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      color: const Color(0xFF3B82F6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 64,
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
                  childInitial,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    childName,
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
                    activityName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Therapist: ${alert.therapistName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildInfoChip(
                        icon: Icons.calendar_month,
                        label: 'Due ${_formatDate(alert.dueDate)}',
                      ),
                      _buildOverdueBadge(overdueDays),
                      _buildStatusBadge(completionStatus),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final normalized = status.trim().toLowerCase();
    Color color;
    String label;

    switch (normalized) {
      case 'submitted':
      case 'in-progress':
        color = const Color(0xFF2563EB);
        label = normalized == 'submitted' ? 'Submitted' : 'In Progress';
        break;
      case 'not-completed':
        color = const Color(0xFFDC2626);
        label = 'Not Completed';
        break;
      case 'pending':
        color = const Color(0xFFB45309);
        label = 'Pending';
        break;
      default:
        color = const Color(0xFF475569);
        label = status.isEmpty ? 'Pending' : status;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildOverdueBadge(int daysOverdue) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFDC2626),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            '$daysOverdue day${daysOverdue == 1 ? '' : 's'} overdue',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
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
              onPressed: _loadAlerts,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.notifications_none, size: 56, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'No overdue activities',
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.notifications_active_outlined,
                size: 56, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'No alerts right now',
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnavailableState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Overdue alerts are available for admin and therapist accounts only.',
          style: TextStyle(color: Colors.grey[700]),
        ),
      ),
    );
  }

  String _formatDate(DateTime? value) {
    if (value == null) return 'N/A';
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}
