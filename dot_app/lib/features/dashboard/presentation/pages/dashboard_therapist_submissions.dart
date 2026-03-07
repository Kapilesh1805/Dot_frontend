import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dot_app/features/dashboard/data/providers/therapist_submissions_provider.dart';

class TherapistSubmissionsPage extends StatefulWidget {
  const TherapistSubmissionsPage({super.key});

  @override
  State<TherapistSubmissionsPage> createState() =>
      _DashboardTherapistSubmissionsState();
}

class _DashboardTherapistSubmissionsState
    extends State<TherapistSubmissionsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TherapistSubmissionsProvider>().loadSubmissions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TherapistSubmissionsProvider>(
      builder: (context, provider, _) {
        return RefreshIndicator(
          onRefresh: provider.loadSubmissions,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Submissions',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Review and approve submitted child activity videos',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 20),
              if (provider.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (provider.error != null && provider.submissions.isEmpty)
                _buildErrorState(provider.error!)
              else if (provider.submissions.isEmpty)
                _buildEmptyState()
              else
                ...provider.submissions
                    .map((item) => _buildSubmissionCard(provider, item)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubmissionCard(
    TherapistSubmissionsProvider provider,
    Map<String, dynamic> submission,
  ) {
    final assignmentId = submission['assignmentId']?.toString() ?? '';
    final childName = submission['childName']?.toString().trim().isNotEmpty ==
            true
        ? submission['childName'].toString().trim()
        : 'Unknown Child';
    final activityName =
        submission['activityName']?.toString().trim().isNotEmpty == true
            ? submission['activityName'].toString().trim()
            : 'Unknown Activity';
    final submittedAt = _formatDate(submission['submittedAt']);
    final videoUrl = submission['completionVideoUrl']?.toString() ?? '';
    final isApproving = provider.isApproving(assignmentId);
    final childInitial = childName.isNotEmpty ? childName[0].toUpperCase() : 'C';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4F8CFF), Color(0xFF3B6FD8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B6FD8).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFF3B6FD8),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3B6FD8).withValues(alpha: 0.35),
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
                  const SizedBox(height: 10),
                  _buildSubmittedChip(submittedAt),
                  if (videoUrl.isEmpty) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Video unavailable',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isApproving || assignmentId.isEmpty
                          ? null
                          : () => _approveSubmission(provider, assignmentId),
                      icon: isApproving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: videoUrl.trim().isEmpty
                          ? null
                          : () => _openVideoLink(videoUrl),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open Video'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmittedChip(String submittedAt) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_month, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            'Submitted $submittedAt',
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

  Future<void> _openVideoLink(String videoUrl) async {
    try {
      final uri = Uri.tryParse(videoUrl.trim());
      final scheme = uri?.scheme.toLowerCase();
      if (uri == null ||
          uri.toString().isEmpty ||
          (scheme != 'http' && scheme != 'https')) {
        throw Exception('Invalid URL');
      }

      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        throw Exception('Could not open URL');
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open video link'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _approveSubmission(
    TherapistSubmissionsProvider provider,
    String assignmentId,
  ) async {
    final success = await provider.approveSubmission(assignmentId);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activity approved successfully'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(provider.error ?? 'Failed to approve activity'),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Icon(Icons.video_library_outlined, size: 56, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'No submitted activities yet',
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

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 56),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(dynamic value) {
    final raw = value?.toString() ?? '';
    if (raw.trim().isEmpty) return 'N/A';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    final local = parsed.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$minute';
  }
}
