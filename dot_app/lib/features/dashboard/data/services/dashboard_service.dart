import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:dot_app/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:dot_app/shared/services/api_service.dart';

class DashboardService {
  final ApiService _apiService = ApiService();

  String _extractErrorMessage(Object error, String fallback) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final msg = data['message'] ?? data['error'];
        if (msg != null) return msg.toString();
      }
      if (data != null) return data.toString();
      return error.message ?? fallback;
    }
    return error.toString();
  }

  Future<DashboardSummaryModel> fetchDashboardSummary() async {
    try {
      final response = await _apiService.get('/api/admin/dashboard-summary');
      if (response is! Map<String, dynamic>) {
        throw Exception('Unexpected dashboard summary response format');
      }
      final data = response['data'];
      if (data is Map<String, dynamic>) {
        return DashboardSummaryModel.fromJson(data);
      }
      throw Exception('Dashboard summary payload missing');
    } catch (e) {
      final message = _extractErrorMessage(e, 'Failed to load dashboard summary');
      debugPrint('DashboardService.fetchDashboardSummary error: $message');
      throw Exception(message);
    }
  }
}
