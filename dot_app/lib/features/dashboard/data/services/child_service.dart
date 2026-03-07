import 'package:dot_app/shared/services/api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ChildService {
  final ApiService _apiService = ApiService();
  static final RegExp _phonePattern = RegExp(r'^[\+]?[1-9][\d]{0,15}$');

  String? _normalizePhoneNumber(String input) {
    final raw = input.trim();
    if (raw.isEmpty) return null;

    String cleaned;
    if (raw.startsWith('+')) {
      final digits = raw.substring(1).replaceAll(RegExp(r'\D'), '');
      cleaned = digits.isEmpty ? '' : '+$digits';
    } else {
      cleaned = raw.replaceAll(RegExp(r'\D'), '');
    }

    if (cleaned.isEmpty) return null;
    return _phonePattern.hasMatch(cleaned) ? cleaned : null;
  }

  String? _normalizeGender(String? input) {
    if (input == null) return null;
    final g = input.trim().toLowerCase();
    if (g.isEmpty) return null;
    if (g == 'prefer-not-to-say') return 'other';
    return ['male', 'female', 'other'].contains(g) ? g : null;
  }

  // Fetch all children (Admin only - sees all children)
  Future<List<dynamic>> fetchChildren() async {
    try {
      final response = await _apiService.get('/api/admin/children');
      debugPrint('fetchChildren response: $response');
      if (response is Map && response['data'] != null) return response['data'] as List<dynamic>;
      return [];
    } catch (e) {
      debugPrint('Error fetching children: $e');
      return [];
    }
  }

  // Fetch children assigned to authenticated therapist
  Future<List<dynamic>> fetchChildrenByTherapist() async {
    try {
      debugPrint('Fetching children for authenticated therapist');
      final response = await _apiService.get('/api/therapist/children');
      debugPrint('fetchChildrenByTherapist response: $response');
      
      if (response is Map && response['data'] != null) {
        final children = response['data'] as List<dynamic>;
        debugPrint('Found ${children.length} children assigned to authenticated therapist');
        return children;
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching children by therapist: $e');
      return [];
    }
  }

  // Fetch children based on role
  Future<List<dynamic>> fetchChildrenByRole({String? role, String? userId}) async {
    try {
      final roleStr = role?.toLowerCase() ?? '';
      debugPrint('🔍 Fetching children for role: $roleStr, userId: $userId');

      // Admin sees all children
      if (roleStr.contains('admin') || roleStr.contains('superadmin')) {
        debugPrint('📍 Admin role - fetching all children');
        return await fetchChildren();
      }
      
      // Therapist sees only assigned children
      if (roleStr.contains('therapist')) {
        debugPrint('📍 Therapist role - fetching assigned children');
        return await fetchChildrenByTherapist();
      }

      // Default: return empty
      debugPrint('⚠️ Unknown role or no matching endpoint');
      return [];
    } catch (e) {
      debugPrint('❌ Error in fetchChildrenByRole: $e');
      return [];
    }
  }

  // Create new child
  Future<Map<String, dynamic>> createChild({
    required String name,
    required String email,
    required String password,
    required int age,
    required String gender,
    required String parentName,
    required String parentContact,
    String? condition,
    String? dateOfBirth,
    String? role,
  }) async {
    try {
      final normalizedGender = _normalizeGender(gender);
      final normalizedPhone = _normalizePhoneNumber(parentContact);
      final data = {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'age': age > 0 ? age : 0,
        if (normalizedGender != null) 'gender': normalizedGender,
        'parentName': parentName.trim(),
        if (normalizedPhone != null) 'phoneNumber': normalizedPhone,
        if (condition != null && condition.trim().isNotEmpty) 'condition': condition.trim(),
        if (dateOfBirth != null && dateOfBirth.trim().isNotEmpty) 'dateOfBirth': dateOfBirth.trim(),
      };

      if ((data['name'] as String).isEmpty) {
        throw Exception('Name is required');
      }
      if ((data['email'] as String).isEmpty) {
        throw Exception('Email is required');
      }
      if (password.trim().isEmpty) {
        throw Exception('Password is required');
      }

      final roleStr = role?.toLowerCase() ?? '';
      Map<String, dynamic> payload;

      if (roleStr.contains('therapist')) {
        payload = {
          'childName': (data['name'] ?? '').toString().trim(),
          'email': (data['email'] ?? '').toString().trim().toLowerCase(),
          'password': data['password'],
          'confirmPassword': data['password'],
          'age': data['age'],
          'gender': data['gender'],
          'condition': data['condition'],
          'parentName': (data['parentName'] ?? '').toString().trim(),
          'phoneNo': (data['phoneNumber'] ?? '').toString().trim(),
          'dateOfBirth': data['dateOfBirth'],
        }..removeWhere((key, value) => value == null);
      } else {
        payload = data;
      }

      final endpoint = roleStr.contains('therapist')
          ? '/api/therapist/children'
          : '/api/admin/children';

      debugPrint('Creating child using endpoint: $endpoint for role: $role');
      final response = await _apiService.post(endpoint, data: payload);
      return response is Map && response['data'] != null ? Map<String, dynamic>.from(response['data']) : <String, dynamic>{};
    } catch (e) {
      if (e is DioException) {
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          final message = responseData['message']?.toString();
          final errors = responseData['errors'];
          if (errors is List && errors.isNotEmpty) {
            final details = errors.map((err) {
              if (err is Map<String, dynamic>) {
                final field = err['field']?.toString() ?? 'field';
                final msg = err['message']?.toString() ?? 'invalid value';
                return '$field: $msg';
              }
              return err.toString();
            }).join('; ');
            throw Exception(message != null && message.isNotEmpty ? '$message: $details' : details);
          }
          if (message != null && message.isNotEmpty) {
            throw Exception(message);
          }
        }
      }
      debugPrint('Error creating child: $e');
      rethrow;
    }
  }

  // Update child by ID
  Future<Map<String, dynamic>> updateChild({
    required String childId,
    required String name,
    required int age,
    required String gender,
    required String parentName,
    required String parentContact,
    String? dateOfBirth,
  }) async {
    try {
      final data = {
        'name': name.isNotEmpty ? name : 'Unknown',
        'age': age > 0 ? age : 0,
        'gender': gender.isNotEmpty ? gender : 'Not Specified',
        'parentName': parentName.isNotEmpty ? parentName : 'Unknown',
        'parentContact': parentContact.isNotEmpty ? parentContact : 'N/A',
        if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
      };

      final response = await _apiService.put('/api/admin/children/$childId', data: data);
      return response is Map && response['data'] != null ? Map<String, dynamic>.from(response['data']) : <String, dynamic>{};
    } catch (e) {
      debugPrint('Error updating child: $e');
      return <String, dynamic>{};
    }
  }

  // Delete child by ID
  Future<bool> deleteChild(String childId) async {
    try {
      await _apiService.delete('/api/admin/user/$childId');
      return true;
    } catch (e) {
      debugPrint('Error deleting child: $e');
      return false;
    }
  }

  // Fetch child details by ID
  Future<Map<String, dynamic>> fetchChildDetails(String childId) async {
    try {
      final response = await _apiService.get('/api/admin/user/$childId');
      return response is Map && response['data'] != null ? Map<String, dynamic>.from(response['data']) : <String, dynamic>{};
    } catch (e) {
      debugPrint('Error fetching child details: $e');
      return <String, dynamic>{};
    }
  }

  // Search children
  Future<List<dynamic>> searchChildren(String query) async {
    try {
      final response = await _apiService.get(
        '/api/admin/users',
        queryParameters: {'role': 'child', 'q': query},
      );
      if (response is Map && response['data'] != null) return response['data'] as List<dynamic>;
      return [];
    } catch (e) {
      debugPrint('Error searching children: $e');
      return [];
    }
  }

  // Fetch child's progress
  Future<Map<String, dynamic>> fetchChildProgress(String childId) async {
    try {
      final response = await _apiService.get('/children/$childId/progress');
      return response is Map<String, dynamic> ? response : <String, dynamic>{};
    } catch (e) {
      debugPrint('Error fetching child progress: $e');
      return <String, dynamic>{};
    }
  }

  // Fetch activity assignments by therapist ID
  Future<List<Map<String, dynamic>>> fetchActivityAssignmentsByTherapist(String therapistId) async {
    try {
      final response = await _apiService.get(
        '/api/admin/activityassignments',
        queryParameters: {
          'therapistId': therapistId,
          'isActive': true,
        },
      );
      if (response is Map && response['data'] != null) {
        return List<Map<String, dynamic>>.from(response['data']);
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching activity assignments: $e');
      return [];
    }
  }

  // Fetch activity assignments for children assigned to a therapist
  Future<List<dynamic>> fetchActivityAssignments(String therapistId) async {
    try {
      final response = await _apiService.get(
        '/api/therapist/$therapistId/activity-assignments',
      );

      if (response is Map && response['data'] != null) {
        return response['data'] as List<dynamic>;
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching activity assignments: $e');
      return [];
    }
  }
}

