import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:dot_app/features/dashboard/data/models/report_models.dart';
import 'package:dot_app/shared/services/api_service.dart';

class ReportService {
  final ApiService _apiService = ApiService();

  int _lastTotal = 0;
  int _lastPage = 1;
  int _lastLimit = 10;

  int get lastTotal => _lastTotal;
  int get lastPage => _lastPage;
  int get lastLimit => _lastLimit;

  String _summaryEndpointForRole(String role) {
    final normalized = role.trim().toLowerCase();
    if (normalized == 'therapist') {
      return '/api/therapist/reports/children-summary';
    }
    return '/api/admin/reports/children-summary';
  }

  String _detailEndpointForRole(String role, String childId) {
    final normalized = role.trim().toLowerCase();
    if (normalized == 'therapist') {
      return '/api/therapist/reports/child/$childId';
    }
    return '/api/admin/reports/child/$childId';
  }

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

  Future<List<ChildReportSummary>> fetchChildReports({
    required String role,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _apiService.get(
        _summaryEndpointForRole(role),
        queryParameters: <String, dynamic>{
          'page': page,
          'limit': limit,
        },
      );

      if (response is! Map<String, dynamic>) {
        throw Exception('Unexpected summary response format');
      }

      _lastTotal = (response['total'] is num) ? (response['total'] as num).toInt() : 0;
      _lastPage = (response['page'] is num) ? (response['page'] as num).toInt() : page;
      _lastLimit = (response['limit'] is num) ? (response['limit'] as num).toInt() : limit;

      final rawList = (response['data'] as List?) ?? const [];
      return rawList
          .whereType<Map>()
          .map((item) => ChildReportSummary.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      final message = _extractErrorMessage(e, 'Failed to load child reports');
      debugPrint('ReportService.fetchChildReports error: $message');
      throw Exception(message);
    }
  }

  Future<ChildReportDetail> fetchChildReportDetail({
    required String role,
    required String childId,
    bool includeActivities = true,
  }) async {
    try {
      final response = await _apiService.get(
        _detailEndpointForRole(role, childId),
        queryParameters: <String, dynamic>{
          'includeActivities': includeActivities,
        },
      );
      if (response is! Map<String, dynamic>) {
        throw Exception('Unexpected report detail response format');
      }
      final data = response['data'];
      if (data is Map<String, dynamic>) {
        return ChildReportDetail.fromJson(data);
      }
      throw Exception('Report detail payload missing');
    } catch (e) {
      final message = _extractErrorMessage(e, 'Failed to load report details');
      debugPrint('ReportService.fetchChildReportDetail error: $message');
      throw Exception(message);
    }
  }

  Future<Map<String, dynamic>> fetchSelfChildReport() async {
    try {
      final response = await _apiService.get('/api/child/report');
      if (response is! Map<String, dynamic>) {
        throw Exception('Unexpected child report response format');
      }
      final data = response['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
      throw Exception('Child report payload missing');
    } catch (e) {
      final message = _extractErrorMessage(e, 'Failed to load child report');
      debugPrint('ReportService.fetchSelfChildReport error: $message');
      throw Exception(message);
    }
  }
}
