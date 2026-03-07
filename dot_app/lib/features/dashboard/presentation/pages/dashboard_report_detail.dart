import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/features/dashboard/data/providers/report_provider.dart';

class DashboardReportDetailPage extends StatefulWidget {
  final String childId;
  final String role;
  final String title;

  const DashboardReportDetailPage({
    super.key,
    required this.childId,
    required this.role,
    required this.title,
  });

  @override
  State<DashboardReportDetailPage> createState() => _DashboardReportDetailPageState();
}

class _DashboardReportDetailPageState extends State<DashboardReportDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportProvider>().loadChildDetail(
            role: widget.role,
            childId: widget.childId,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Consumer<ReportProvider>(
        builder: (context, provider, _) {
          if (provider.isDetailLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.detailErrorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
                    const SizedBox(height: 12),
                    Text(
                      provider.detailErrorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        provider.loadChildDetail(role: widget.role, childId: widget.childId);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final detail = provider.selectedChildDetail;
          if (detail == null) {
            return const Center(child: Text('No report data available'));
          }

          final completed = detail.stats.completed;
          final inProgress = detail.stats.inProgress;
          final pending = detail.stats.pending;
          final total = detail.stats.total;
          final completionRate = detail.stats.completionRate;
          final activities = detail.activities;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoCard(
                  childName: detail.childName,
                  therapistName: detail.therapistName,
                  completionRate: completionRate,
                  total: total,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Activity Status',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: ReportDonutChart(
                            completed: completed,
                            inProgress: inProgress,
                            pending: pending,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildLegendItem('Completed', completed, const Color(0xFF10B981)),
                        _buildLegendItem('In Progress', inProgress, const Color(0xFF3B82F6)),
                        _buildLegendItem('Pending', pending, const Color(0xFFF59E0B)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (activities.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No activity entries available for this child.'),
                    ),
                  )
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Activities',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: activities.length,
                            separatorBuilder: (_, __) => const Divider(height: 16),
                            itemBuilder: (context, index) {
                              final item = activities[index];
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.activityName,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Status: ${_formatStatusLabel(item.completionStatus)}',
                                    style: const TextStyle(color: Colors.black54),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard({
    required String childName,
    required String therapistName,
    required int completionRate,
    required int total,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFF3B82F6),
              child: Text(
                childName.isNotEmpty ? childName[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    childName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text('Therapist: $therapistName'),
                  const SizedBox(height: 4),
                  Text('Completion: $completionRate% | Total: $total'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text('$label: $count'),
        ],
      ),
    );
  }

  String _formatStatusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'Completed';
      case 'in-progress':
        return 'In Progress';
      case 'submitted':
        return 'In Progress';
      case 'pending':
        return 'Pending';
      case 'not-completed':
        return 'Pending';
      default:
        return status.isEmpty ? 'Pending' : status;
    }
  }
}

class ReportDonutChart extends StatelessWidget {
  final int completed;
  final int inProgress;
  final int pending;

  const ReportDonutChart({
    super.key,
    required this.completed,
    required this.inProgress,
    required this.pending,
  });

  @override
  Widget build(BuildContext context) {
    final total = completed + inProgress + pending;
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(220, 220),
            painter: _DonutPainter(
              completed: completed,
              inProgress: inProgress,
              pending: pending,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$total',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              const Text(
                'Total',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final int completed;
  final int inProgress;
  final int pending;

  _DonutPainter({
    required this.completed,
    required this.inProgress,
    required this.pending,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 26.0;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final total = completed + inProgress + pending;
    if (total <= 0) {
      paint.color = Colors.grey.shade300;
      canvas.drawCircle(center, radius - (strokeWidth / 2), paint);
      return;
    }

    final values = <int>[completed, inProgress, pending];
    final colors = <Color>[
      const Color(0xFF10B981),
      const Color(0xFF3B82F6),
      const Color(0xFFF59E0B),
    ];

    var startAngle = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      if (value <= 0) continue;
      final sweep = (value / total) * math.pi * 2;
      paint.color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - (strokeWidth / 2)),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return completed != oldDelegate.completed ||
        inProgress != oldDelegate.inProgress ||
        pending != oldDelegate.pending;
  }
}
