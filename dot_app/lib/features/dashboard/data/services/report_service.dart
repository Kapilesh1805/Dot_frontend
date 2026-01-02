import 'package:dot_app/shared/services/api_service.dart';

class ReportService {
  final ApiService _apiService = ApiService();

  /// Fetch report for a specific child
  /// 
  /// Endpoint: GET /reports/child/{childId}
  /// 
  /// Request Parameters:
  /// - childId: The ID of the child for which to fetch the report
  /// 
  /// Response Format:
  /// {
  ///   "childId": "child_001",
  ///   "childName": "Emma",
  ///   "grade": "Grade 2",
  ///   "reportPeriod": "September 2025",
  ///   "totalSessions": 12,
  ///   "completedActivities": 45,
  ///   "stagesOfPlay": {
  ///     "labels": ["Week 1", "Week 2", "Week 3", "Week 4"],
  ///     "data": [65, 70, 72, 78]
  ///   },
  ///   "stagesOfCognitive": {
  ///     "labels": ["Week 1", "Week 2", "Week 3", "Week 4"],
  ///     "data": [60, 65, 70, 75]
  ///   },
  ///   "feedback": "Great progress in communication skills",
  ///   "improvementAreas": ["Pronunciation", "Listening skills"],
  ///   "strengths": ["Social interaction", "Following instructions"]
  /// }
  Future<Map<String, dynamic>> fetchChildReport(String childId) async {
    try {
      final response = await _apiService.get('/reports/child/$childId');
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Error fetching child report: $e');
      rethrow;
    }
  }

  /// Fetch activity report for a specific child
  /// 
  /// Endpoint: GET /reports/activities/{childId}
  /// 
  /// Request Parameters:
  /// - childId: The ID of the child for which to fetch activity report
  /// 
  /// Response Format:
  /// {
  ///   "childId": "child_001",
  ///   "totalActivities": 45,
  ///   "completedActivities": 40,
  ///   "pendingActivities": 5,
  ///   "activities": [
  ///     {
  ///       "id": "activity_001",
  ///       "name": "Speech Drill",
  ///       "status": "Completed",
  ///       "date": "2025-12-01",
  ///       "duration": 30,
  ///       "therapist": "Dr. Sarah"
  ///     }
  ///   ],
  ///   "reportPeriod": "December 2025"
  /// }
  Future<Map<String, dynamic>> fetchActivityReport(String childId) async {
    try {
      final response = await _apiService.get('/reports/activities/$childId');
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Error fetching activity report: $e');
      rethrow;
    }
  }

  /// Fetch progress statistics for a specific child
  /// 
  /// Endpoint: GET /reports/progress/{childId}
  /// 
  /// Request Parameters:
  /// - childId: The ID of the child for which to fetch progress
  /// 
  /// Response Format:
  /// {
  ///   "childId": "child_001",
  ///   "progressMetrics": {
  ///     "stagesOfPlay": {
  ///       "currentStage": 3,
  ///       "progressPercentage": 75,
  ///       "weeklyData": [65, 70, 72, 78],
  ///       "trend": "improving"
  ///     },
  ///     "stagesOfCognitive": {
  ///       "currentStage": 3,
  ///       "progressPercentage": 70,
  ///       "weeklyData": [60, 65, 70, 75],
  ///       "trend": "improving"
  ///     }
  ///   },
  ///   "overallProgress": 72.5,
  ///   "lastUpdated": "2025-12-15"
  /// }
  Future<Map<String, dynamic>> fetchProgressStatistics(String childId) async {
    try {
      final response = await _apiService.get('/reports/progress/$childId');
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Error fetching progress statistics: $e');
      rethrow;
    }
  }

  /// Fetch detailed feedback for a specific child
  /// 
  /// Endpoint: GET /reports/feedback/{childId}
  /// 
  /// Request Parameters:
  /// - childId: The ID of the child for which to fetch feedback
  /// 
  /// Response Format:
  /// {
  ///   "childId": "child_001",
  ///   "overallFeedback": "Great progress in communication skills",
  ///   "strengths": [
  ///     "Social interaction",
  ///     "Following instructions",
  ///     "Listening skills"
  ///   ],
  ///   "improvementAreas": [
  ///     "Pronunciation",
  ///     "Speaking confidence",
  ///     "Vocabulary expansion"
  ///   ],
  ///   "recommendations": [
  ///     "Continue speech drills",
  ///     "Practice with peer group",
  ///     "Use visual aids for vocabulary"
  ///   ],
  ///   "nextSteps": "Prepare for advanced communication activities",
  ///   "feedbackDate": "2025-12-15"
  /// }
  Future<Map<String, dynamic>> fetchDetailedFeedback(String childId) async {
    try {
      final response = await _apiService.get('/reports/feedback/$childId');
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Error fetching detailed feedback: $e');
      rethrow;
    }
  }

  /// Fetch comparison reports between two children
  /// 
  /// Endpoint: GET /reports/compare?child1Id={id1}&child2Id={id2}
  /// 
  /// Request Parameters:
  /// - child1Id: The ID of the first child
  /// - child2Id: The ID of the second child
  /// 
  /// Response Format:
  /// {
  ///   "child1": {
  ///     "childId": "child_001",
  ///     "childName": "Emma",
  ///     "overallProgress": 75
  ///   },
  ///   "child2": {
  ///     "childId": "child_002",
  ///     "childName": "John",
  ///     "overallProgress": 68
  ///   },
  ///   "comparison": {
  ///     "progressDifference": 7,
  ///     "strengthComparison": {...},
  ///     "improvementComparison": {...}
  ///   }
  /// }
  Future<Map<String, dynamic>> compareChildReports(
    String child1Id,
    String child2Id,
  ) async {
    try {
      final response = await _apiService.get(
        '/reports/compare',
        queryParameters: {
          'child1Id': child1Id,
          'child2Id': child2Id,
        },
      );
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Error fetching comparison reports: $e');
      rethrow;
    }
  }

  /// Generate PDF report for a specific child
  /// 
  /// Endpoint: POST /reports/generate-pdf/{childId}
  /// 
  /// Request Body:
  /// {
  ///   "reportType": "comprehensive", // or "summary"
  ///   "includeCharts": true,
  ///   "includeFeedback": true
  /// }
  /// 
  /// Response Format:
  /// {
  ///   "reportId": "report_001",
  ///   "pdfUrl": "https://api.example.com/pdfs/report_001.pdf",
  ///   "generatedAt": "2025-12-15T10:30:00Z",
  ///   "expiresAt": "2025-12-22T10:30:00Z"
  /// }
  Future<Map<String, dynamic>> generatePDFReport(
    String childId, {
    String reportType = 'comprehensive',
    bool includeCharts = true,
    bool includeFeedback = true,
  }) async {
    try {
      final response = await _apiService.post(
        '/reports/generate-pdf/$childId',
        data: {
          'reportType': reportType,
          'includeCharts': includeCharts,
          'includeFeedback': includeFeedback,
        },
      );
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Error generating PDF report: $e');
      rethrow;
    }
  }

  /// Export report data in CSV format
  /// 
  /// Endpoint: GET /reports/export-csv/{childId}?format=csv
  /// 
  /// Request Parameters:
  /// - childId: The ID of the child for which to export data
  /// - format: Export format (csv, xlsx)
  /// 
  /// Response: Binary file (CSV/Excel)
  Future<void> exportReportAsCSV(
    String childId, {
    String format = 'csv',
  }) async {
    try {
      final response = await _apiService.get(
        '/reports/export-csv/$childId',
        queryParameters: {'format': format},
      );
      // Handle file download
      print('File exported successfully: $response');
    } catch (e) {
      print('Error exporting report: $e');
      rethrow;
    }
  }
}
