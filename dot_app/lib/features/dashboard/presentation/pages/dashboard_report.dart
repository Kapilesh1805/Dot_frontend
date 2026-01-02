import 'package:flutter/material.dart';
import 'package:dot_app/core/themes/app_theme.dart';

class DashboardReport extends StatefulWidget {
  const DashboardReport({Key? key}) : super(key: key);

  @override
  State<DashboardReport> createState() => _DashboardReportState();
}

class _DashboardReportState extends State<DashboardReport> {
  List<dynamic> _children = [];
  Map<String, dynamic> _selectedChildReport = {};
  String? _selectedChildId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    // ========================================
    // 🔧 BACKEND CONNECTIVITY - REPORT CHILDREN LIST
    // ========================================
    // Endpoint: GET /children/list
    // Service Method: ChildService.fetchChildren()
    // Response Format: List<Child> with id, name, grade
    // Used To: Populate dropdown for report selection
    // ========================================
    setState(() => _loading = true);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _children = [];
        _loading = false;
      });
    } catch (e) {
      print('Error loading children: $e');
      setState(() {
        _children = [];
        _loading = false;
      });
    }
  }

  Future<void> _loadChildReport(String childId) async {
    // ========================================
    // 🔧 BACKEND CONNECTIVITY - CHILD REPORT
    // ========================================
    // Endpoint: GET /reports/child/{id}
    // Service Method: ReportService.fetchChildReport(childId)
    // Path Parameter: id (child ID)
    // Expected Response: Report Object
    // Response Format: {
    //   childId: string,
    //   childName: string,
    //   grade: string,
    //   reportPeriod: string,
    //   totalSessions: number,
    //   completedActivities: number,
    //   stagesOfPlay: { labels: string[], data: number[] },
    //   stagesOfCognitive: { labels: string[], data: number[] },
    //   feedback: string,
    //   improvementAreas: string[],
    //   strengths: string[],
    //   progressPercentage: number
    // }
    // ========================================

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _selectedChildReport = {
          'childId': childId,
          'childName': _children.firstWhere((c) => c['id'] == childId, orElse: () => {})['name'] ?? 'N/A',
          'condition': _children.firstWhere((c) => c['id'] == childId, orElse: () => {})['condition'] ?? 'N/A',
          'reportPeriod': 'December 2025',
          'totalSessions': 12,
          'completedActivities': 45,
          'stagesOfPlay': {
            'labels': ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
            'data': [65, 70, 72, 78],
          },
          'stagesOfCognitive': {
            'labels': ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
            'data': [60, 65, 70, 75],
          },
          'feedback': 'Great progress in communication skills and social interaction',
          'improvementAreas': ['Pronunciation', 'Listening skills'],
          'strengths': ['Social interaction', 'Following instructions'],
        };
      });
    } catch (e) {
      print('Error loading report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Reports',
            style: Theme.of(context)
                .textTheme
                .displaySmall
                ?.copyWith(color: AppTheme.textPrimaryColor),
          ),
          const SizedBox(height: 24),

          // Child Selection Dropdown
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_children.isEmpty)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment,
                    size: 64,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No children to report',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add children first to view their reports',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Child Selection
                DropdownButtonFormField<String>(
                  value: _selectedChildId,
                  decoration: InputDecoration(
                    labelText: 'Select Child',
                    hintText: 'Choose a child to view report',
                    prefixIcon: const Icon(Icons.child_care),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: _children.map((child) {
                    return DropdownMenuItem<String>(
                      value: child['id'] ?? '',
                      child: Text(child['name'] ?? 'N/A'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedChildId = value);
                      _loadChildReport(value);
                    }
                  },
                ),
                const SizedBox(height: 24),

                // Report Details (if child selected)
                if (_selectedChildReport.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Feedback Section (blue button style)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF3B82F6).withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'FEEDBACK',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _selectedChildReport['feedback'] ?? 'N/A',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Report Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedChildReport['childName'] ?? 'N/A',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _selectedChildReport['grade'] ?? 'N/A',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF4CAF50), width: 1),
                            ),
                            child: Text(
                              _selectedChildReport['reportPeriod'] ?? 'N/A',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Stats Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatBox(
                              label: 'Total Sessions',
                              value: '${_selectedChildReport['totalSessions'] ?? 0}',
                              icon: Icons.calendar_today,
                              color: const Color(0xFF3B82F6),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatBox(
                              label: 'Completed Activities',
                              value: '${_selectedChildReport['completedActivities'] ?? 0}',
                              icon: Icons.assignment_turned_in,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Stages of Play Chart
                      _buildChartSection(
                        title: 'Stages of Play',
                        data: _selectedChildReport['stagesOfPlay'],
                      ),
                      const SizedBox(height: 24),

                      // Stages of Cognitive Chart
                      _buildChartSection(
                        title: 'Stages of Cognitive',
                        data: _selectedChildReport['stagesOfCognitive'],
                      ),
                      const SizedBox(height: 24),

                      // Improvement Areas
                      _buildSection(
                        title: 'Areas for Improvement',
                        icon: Icons.trending_up,
                        color: const Color(0xFFFF6B6B),
                        items: List<String>.from(_selectedChildReport['improvementAreas'] ?? []),
                      ),
                      const SizedBox(height: 16),

                      // Strengths
                      _buildSection(
                        title: 'Strengths',
                        icon: Icons.star,
                        color: const Color(0xFFFFD93D),
                        items: List<String>.from(_selectedChildReport['strengths'] ?? []),
                      ),
                    ],
                  )
                else if (_selectedChildId != null)
                  const Center(child: CircularProgressIndicator()),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection({
    required String title,
    required Map<String, dynamic>? data,
  }) {
    if (data == null) return const SizedBox();

    final labels = List<String>.from(data['labels'] ?? []);
    final values = List<int>.from(data['data'] ?? []);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          // Simple bar chart representation
          Column(
            children: List.generate(labels.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      labels[index],
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: values[index] / 100,
                        minHeight: 24,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getChartColor(index),
                        ),
                        semanticsLabel: '${values[index]}%',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${values[index]}%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<String> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text(
              'No items',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF4B5563),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Color _getChartColor(int index) {
    final colors = [
      const Color(0xFF4ECDC4), // Teal
      const Color(0xFFFF6B6B), // Red
      const Color(0xFFFFD93D), // Yellow
      const Color(0xFF6BCB77), // Green
    ];
    return colors[index % colors.length];
  }
}
