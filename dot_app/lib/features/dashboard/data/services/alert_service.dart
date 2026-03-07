import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:dot_app/features/dashboard/data/models/overdue_alert_model.dart';
import 'package:dot_app/shared/services/api_service.dart';

class AlertService {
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

  int _toInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  Future<Map<String, dynamic>> _fetchOverdueAlertsByEndpoint({
    required String endpoint,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      print('🔔 Fetching therapist overdue alerts...');
      final response = await _apiService.get(
        endpoint,
        queryParameters: <String, dynamic>{
          'page': page,
          'limit': limit,
        },
      );

      if (response is! Map<String, dynamic>) {
        throw Exception('Unexpected overdue alerts response format');
      }

      final rawList = (response['data'] as List?) ?? const [];
      final alerts = rawList
          .whereType<Map>()
          .map((item) => OverdueAlertModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      return <String, dynamic>{
        'success': response['success'] == true,
        'total': _toInt(response['total']),
        'page': page,
        'limit': limit,
        'data': alerts,
      };
    } catch (e) {
      final message = _extractErrorMessage(e, 'Failed to load overdue alerts');
      debugPrint('AlertService.fetchOverdueAlerts error: $message');
      throw Exception(message);
    }
  }

  Future<Map<String, dynamic>> fetchOverdueAlerts({
    int page = 1,
    int limit = 10,
  }) async {
    return _fetchOverdueAlertsByEndpoint(
      endpoint: '/api/therapist/alerts/overdue',
      page: page,
      limit: limit,
    );
  }

  Future<Map<String, dynamic>> fetchOverdueAlertsForRole({
    required String role,
    int page = 1,
    int limit = 10,
  }) async {
    final normalized = role.trim().toLowerCase();
    final endpoint = (normalized == 'superuser' ||
            normalized == 'admin' ||
            normalized == 'super_admin')
        ? '/api/admin/alerts/overdue'
        : '/api/therapist/alerts/overdue';

    return _fetchOverdueAlertsByEndpoint(
      endpoint: endpoint,
      page: page,
      limit: limit,
    );
  }
}
