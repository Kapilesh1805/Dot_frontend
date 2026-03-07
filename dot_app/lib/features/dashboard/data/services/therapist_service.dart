import 'package:dot_app/shared/services/api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class TherapistService {
  final ApiService _apiService = ApiService();
  static final RegExp _phonePattern = RegExp(r'^[\+]?[1-9][\d]{0,15}$');

  String? _normalizePhoneNumber(String input) {
    final raw = input.trim();
    if (raw.isEmpty) return null;

    // Remove common formatting characters while keeping an optional leading +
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

  // Fetch all therapists
  Future<List<dynamic>> fetchTherapists() async {
    try {
      // Backend call: GET /therapists/list
      // Expected response: [
      //   {
      //     "id": "therapist_001",
      //     "name": "Dr. John Smith",
      //     "age": 35,
      //     "gender": "Male",
      //     "contactNo": "+1-555-0101",
      //     "email": "john@example.com",
      //     "address": "123 Medical St, Health City",
      //     "qualification": "M.S. Speech Language Pathology",
      //     "experience": "8 years"
      //   },
      //   ...
      // ]

      final response = await _apiService.get('/api/admin/therapists');
      if (response is Map && response['data'] != null) return response['data'] as List<dynamic>;
      return [];
    } catch (e) {
      debugPrint('Error fetching therapists: $e');
      return [];
    }
  }

  // Create new therapist
  Future<Map<String, dynamic>> createTherapist({
    required String name,
    required String password,
    required int age,
    required String gender,
    required String contactNo,
    required String email,
    required String address,
    required String qualification,
    required String experience,
  }) async {
    try {
      // Backend call: POST /therapists/create
      // Expected request: {
      //   "name": "Dr. John Smith",
      //   "age": 35,
      //   "gender": "Male",
      //   "contactNo": "+1-555-0101",
      //   "email": "john@example.com",
      //   "address": "123 Medical St, Health City",
      //   "qualification": "M.S. Speech Language Pathology",
      //   "experience": "8 years"
      // }
      // Expected response: {
      //   "id": "therapist_001",
      //   "name": "Dr. John Smith",
      //   "message": "Therapist created successfully"
      // }

      final normalizedPhone = _normalizePhoneNumber(contactNo);
      final data = {
        'name': name.trim(),
        'password': password,
        'age': age,
        'gender': gender,
        // Backend create route expects `phoneNumber`; keep `contactNo` for compatibility/logging.
        if (normalizedPhone != null) 'phoneNumber': normalizedPhone,
        'contactNo': contactNo.trim(),
        'email': email.trim(),
        'address': address.trim(),
        'qualification': qualification.trim(),
        'experience': experience.trim(),
      };

      if (data['name'] == null || (data['name'] as String).isEmpty) {
        throw Exception('Name is required');
      }
      if ((data['email'] as String).isEmpty) {
        throw Exception('Email is required');
      }
      if (password.isEmpty) {
        throw Exception('Password is required');
      }

      debugPrint('POST /api/admin/therapists -> sending therapist create payload (password omitted from logs)');
      final response = await _apiService.post('/api/admin/therapists', data: data);
      debugPrint('POST /api/admin/therapists -> response: $response');
      return response is Map && response['data'] != null ? Map<String, dynamic>.from(response['data']) : <String, dynamic>{};
    } catch (e) {
      if (e is DioException) {
        debugPrint('POST /api/admin/therapists failed: status=${e.response?.statusCode}, data=${e.response?.data}');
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
      debugPrint('Error creating therapist: $e');
      rethrow;
    }
  }

  // Update therapist by ID
  Future<Map<String, dynamic>> updateTherapist({
    required String therapistId,
    required String name,
    required int age,
    required String gender,
    required String contactNo,
    required String email,
    required String address,
    required String qualification,
    required String experience,
  }) async {
    try {
      // Backend call: PUT /therapists/{id}
      // Expected request: {
      //   "name": "Dr. John Smith",
      //   "age": 35,
      //   "gender": "Male",
      //   "contactNo": "+1-555-0101",
      //   "email": "john@example.com",
      //   "address": "123 Medical St, Health City",
      //   "qualification": "M.S. Speech Language Pathology",
      //   "experience": "8 years"
      // }
      // Expected response: {
      //   "id": "therapist_001",
      //   "message": "Therapist updated successfully"
      // }

      final data = {
        'name': name,
        'age': age,
        'gender': gender,
        'contactNo': contactNo,
        'email': email,
        'address': address,
        'qualification': qualification,
        'experience': experience,
      };

      final response = await _apiService.put('/api/admin/user/$therapistId', data: data);
      final respData = response is Map && response['data'] != null ? Map<String, dynamic>.from(response['data']) : <String, dynamic>{};
      // Normalize id property for consistent frontend usage
      if (respData.isNotEmpty) {
        if (respData['id'] == null && respData['_id'] != null) {
          respData['id'] = respData['_id'].toString();
        }
      }
      return respData;
    } catch (e) {
      debugPrint('Error updating therapist: $e');
      return <String, dynamic>{};
    }
  }

  // Delete therapist by ID
  Future<bool> deleteTherapist(String therapistId) async {
    try {
      // Backend call: DELETE /therapists/{id}
      // Expected response: {
      //   "message": "Therapist deleted successfully"
      // }

      await _apiService.delete('/api/admin/user/$therapistId');
      return true;
    } catch (e) {
      debugPrint('Error deleting therapist: $e');
      return false;
    }
  }

  // Fetch therapist details by ID
  Future<Map<String, dynamic>> fetchTherapistDetails(String therapistId) async {
    try {
      // Backend call: GET /therapists/{id}
      // Expected response: {
      //   "id": "therapist_001",
      //   "name": "Dr. John Smith",
      //   "age": 35,
      //   "gender": "Male",
      //   "contactNo": "+1-555-0101",
      //   "email": "john@example.com",
      //   "address": "123 Medical St, Health City",
      //   "qualification": "M.S. Speech Language Pathology",
      //   "experience": "8 years",
      //   "childrenAssigned": 5,
      //   "activeSessions": 3
      // }

      final response = await _apiService.get('/api/admin/user/$therapistId');
      return response is Map && response['data'] != null ? Map<String, dynamic>.from(response['data']) : <String, dynamic>{};
    } catch (e) {
      debugPrint('Error fetching therapist details: $e');
      return <String, dynamic>{};
    }
  }

  // Search therapists
  Future<List<dynamic>> searchTherapists(String query) async {
    try {
      // Backend call: GET /therapists/search?q=query
      // Expected response: [
      //   {
      //     "id": "therapist_001",
      //     "name": "Dr. John Smith",
      //     ...
      //   }
      // ]

      final response = await _apiService.get(
        '/api/admin/users',
        queryParameters: {'role': 'therapist', 'q': query},
      );
      if (response is Map && response['data'] != null) return response['data'] as List<dynamic>;
      return [];
    } catch (e) {
      debugPrint('Error searching therapists: $e');
      return [];
    }
  }

  /// Assign a therapist to a child. If [withActivities] is true the server will also
  /// create assignments for any existing therapist-created activities for that child.
  Future<Map<String, dynamic>> assignTherapistToChild({
    required String childId,
    required String therapistId,
    bool withActivities = true,
  }) async {
    try {
      final endpoint = withActivities
        ? '/api/admin/children/$childId/assign-therapist-with-activities'
        : '/api/admin/children/$childId/assign-therapist';

      final response = await _apiService.put(endpoint, data: { 'therapistId': therapistId });
      return response is Map ? Map<String, dynamic>.from(response) : <String, dynamic>{};
    } catch (e) {
      debugPrint('Error assigning therapist to child: $e');
      return <String, dynamic>{};
    }
  }

  /// Assign therapist to child via admin endpoint.
  /// Primary call uses POST /api/admin/children/{childId}/assign-therapist as requested by current API contract.
  /// Falls back to PUT for compatibility with older backend deployments.
  Future<Map<String, dynamic>> assignTherapistToChildByAdmin({
    required String childId,
    required String therapistId,
  }) async {
    final endpoint = '/api/admin/children/$childId/assign-therapist';
    final payload = {'therapistId': therapistId};

    try {
      final response = await _apiService.post(endpoint, data: payload);
      return response is Map ? Map<String, dynamic>.from(response) : <String, dynamic>{};
    } on DioException catch (e) {
      final status = e.response?.statusCode ?? 0;
      if (status == 404 || status == 405) {
        final fallbackResponse = await _apiService.put(endpoint, data: payload);
        return fallbackResponse is Map
            ? Map<String, dynamic>.from(fallbackResponse)
            : <String, dynamic>{};
      }
      rethrow;
    } catch (e) {
      debugPrint('Error assigning therapist to child via admin endpoint: $e');
      rethrow;
    }
  }

  // Fetch activities created by therapist
  Future<List<Map<String, dynamic>>> fetchActivitiesByTherapist(String therapistId) async {
    try {
      final response = await _apiService.get(
        '/api/admin/activities',
        queryParameters: {
          'createdBy': therapistId,
        },
      );
      debugPrint('fetchActivitiesByTherapist response: $response');
      if (response is Map && response['data'] != null) {
        return List<Map<String, dynamic>>.from(response['data']);
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching activities: $e');
      return [];
    }
  }

  // Fetch therapist name by ID
  Future<String?> fetchTherapistName(String therapistId) async {
    try {
      // Backend call: GET /therapists/{id}
      // Expected response: {
      //   "id": "therapist_001",
      //   "name": "Dr. John Smith",
      //   ...
      // }

      final response = await _apiService.get('/api/admin/user/$therapistId');
      if (response is Map && response['data'] != null) {
        return response['data']['name'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching therapist name: $e');
      return null;
    }
  }
}

