import 'package:dot_app/shared/services/api_service.dart';
import 'package:dot_app/features/dashboard/data/models/activity_model.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:flutter/foundation.dart';
import 'package:mime/mime.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io' show File;

class ActivityService {
  final ApiService _api = ApiService();
  int? _lastDeleteStatusCode;
  int? get lastDeleteStatusCode => _lastDeleteStatusCode;
  Future<String?> _getCurrentUserRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');
      if (token == null || token.isEmpty) return null;

      final parts = token.split('.');
      if (parts.length != 3) return null;

      final normalizedPayload = base64Url.normalize(parts[1]);
      final payloadString = utf8.decode(base64Url.decode(normalizedPayload));
      final payload = jsonDecode(payloadString);

      if (payload is Map<String, dynamic>) {
        final role = payload['role'] ?? payload['userRole'] ?? payload['roleName'];
        return role?.toString();
      }
    } catch (e) {
      debugPrint('Unable to resolve current user role for activity creation: $e');
    }
    return null;
  }

  // ==================== ACTIVITY SCHEDULES & STATS ====================

  /// Fetch activity schedules from backend
  /// 
  /// Endpoint: GET /activities/schedule
  /// 
  /// Response Format: List of scheduled activities
  /// [{
  ///   _id: ObjectId,
  ///   childId: string,
  ///   therapistId: string,
  ///   activityType: string,
  ///   sessionTime: datetime,
  ///   notes: string,
  ///   status: "scheduled" | "completed" | "cancelled"
  /// }]
  Future<List<dynamic>> fetchActivitySchedules() async {
    try {
      final response = await _api.get('/activities/schedule');
      
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is List) return data;
        return [];
      } else if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      debugPrint('âŒ Error fetching activity schedules: $e');
      return [];
    }
  }

  /// Fetch activity statistics from backend
  /// 
  /// Endpoint: GET /activities/stats
  /// 
  /// Response Format: Statistics object
  /// {
  ///   totalTherapist: number,
  ///   childrenEnrolled: number,
  ///   activeProgram: number,
  ///   pendingProgram: number
  /// }
  Future<Map<String, int>> fetchActivityStats() async {
    try {
      final response = await _api.get('/activities/stats');
      
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          return {
            'totalTherapist': (data['totalTherapist'] ?? 0) as int,
            'childrenEnrolled': (data['childrenEnrolled'] ?? 0) as int,
            'activeProgram': (data['activeProgram'] ?? 0) as int,
            'pendingProgram': (data['pendingProgram'] ?? 0) as int,
          };
        }
      } else if (response is Map<String, dynamic>) {
        return {
          'totalTherapist': (response['totalTherapist'] ?? 0) as int,
          'childrenEnrolled': (response['childrenEnrolled'] ?? 0) as int,
          'activeProgram': (response['activeProgram'] ?? 0) as int,
          'pendingProgram': (response['pendingProgram'] ?? 0) as int,
        };
      }
      return {};
    } catch (e) {
      debugPrint('âŒ Error fetching activity stats: $e');
      return {};
    }
  }

  // ==================== ACTIVITY CREATION ====================

  /// Create a new activity session
  /// 
  /// Endpoint: POST /activities/create
  /// 
  /// Request Body:
  /// {
  ///   childId: string,
  ///   therapistId: string,
  ///   sessionTime: string (datetime),
  ///   activityType: string,
  ///   notes: string (optional)
  /// }
  /// 
  /// Response Format: { success: boolean }
  Future<bool> createActivity({
    required String childId,
    required String therapistId,
    required String sessionTime,
    required String activityType,
    String? notes,
  }) async {
    try {
      debugPrint('âœï¸ Creating activity session');
      
      final body = {
        'childId': childId,
        'therapistId': therapistId,
        'sessionTime': sessionTime,
        'activityType': activityType,
        if (notes != null) 'notes': notes,
      };

      final response = await _api.post('/activities/create', data: body);
      
      if (response is Map<String, dynamic>) {
        return response['success'] ?? false;
      }
      return false;
    } catch (e) {
      debugPrint('âŒ Error creating activity: $e');
      return false;
    }
  }

  /// Create a therapist activity which will be assigned to their children
  /// Supports JSON mode (no image) and multipart mode (with image).
  ///
  /// Endpoint: POST /api/therapist/activities
  ///
  /// Request Body:
  /// {
  ///   name: string (required),
  ///   description: string (required),
  ///   steps: string[] (required),
  ///   assistance: string (optional),
  ///   dueDate: string (optional),
  ///   durationMinutes: number (optional),
  ///   image: File (optional)
  /// }
  Future<Map<String, dynamic>> createTherapistActivity({
    required String name,
    required String description,
    required List<String> steps,
    String? assistance,
    String? dueDate,
    int? durationMinutes,
    List<int>? imageBytes,
    String? imageFilename,
  }) async {
    try {
      final normalizedName = name.trim();
      final normalizedDescription = description.trim();
      final normalizedSteps = steps
          .map((step) => step.trim())
          .where((step) => step.isNotEmpty)
          .toList();
      final normalizedAssistance = assistance?.trim();
      final normalizedDueDate = dueDate?.trim();
      final hasProvidedDueDate =
          normalizedDueDate != null && normalizedDueDate.isNotEmpty;
      int? normalizedDurationMinutes = durationMinutes;

      if (normalizedName.isEmpty) {
        return {'success': false, 'message': 'Activity name is required'};
      }
      if (normalizedDescription.isEmpty) {
        return {'success': false, 'message': 'Description is required'};
      }
      if (normalizedSteps.isEmpty) {
        return {'success': false, 'message': 'At least one step is required'};
      }
      if (normalizedDurationMinutes != null &&
          (normalizedDurationMinutes <= 0 ||
              normalizedDurationMinutes > 240)) {
        return {
          'success': false,
          'message': 'Duration must be a positive number up to 240 minutes',
        };
      }

      final currentUserRole = await _getCurrentUserRole();
      final role = (currentUserRole ?? '').toLowerCase();
      final isTherapist = role == 'therapist';
      final endpoint = isTherapist
          ? '/api/therapist/activities'
          : '/api/admin/activities';

      final hasImage =
          imageBytes != null &&
          imageFilename != null &&
          imageFilename.trim().isNotEmpty;
      final shouldUseMultipart = hasImage;

      if (imageBytes != null && !hasImage) {
        return {'success': false, 'message': 'Image filename is required'};
      }

      final Map<String, dynamic> basePayload = {
        'name': normalizedName,
        'description': normalizedDescription,
        'steps': normalizedSteps,
        if (normalizedAssistance != null && normalizedAssistance.isNotEmpty)
          'assistance': normalizedAssistance,
        if (hasProvidedDueDate)
          'dueDate': normalizedDueDate!,
        if (normalizedDurationMinutes != null)
          'durationMinutes': normalizedDurationMinutes,
      };
      debugPrint(
        'durationMinutes present in JSON payload: ${basePayload.containsKey('durationMinutes')} (value: ${basePayload['durationMinutes']})',
      );
      if (hasProvidedDueDate && !basePayload.containsKey('dueDate')) {
        return {
          'success': false,
          'message': 'dueDate was provided but not included in request payload',
        };
      }
      debugPrint(
        'Assign activity payload: ${{
          'activityId': 'created_on_server',
          'childId': 'assigned_on_server',
          'dueDate': normalizedDueDate,
          'durationMinutes': normalizedDurationMinutes,
        }}',
      );

      dynamic requestData = basePayload;

      if (shouldUseMultipart) {
        final safeFilename = imageFilename!.trim();
        final extension = safeFilename.split('.').last.toLowerCase();
        var mimeType = 'image/jpeg';
        if (extension == 'png') {
          mimeType = 'image/png';
        } else if (extension == 'gif') {
          mimeType = 'image/gif';
        } else if (extension == 'webp') {
          mimeType = 'image/webp';
        }

        final formData = FormData();
        formData.fields.add(MapEntry('name', normalizedName));
        formData.fields.add(MapEntry('description', normalizedDescription));
        formData.fields.add(
          MapEntry('steps', jsonEncode(normalizedSteps)),
        );
        if (normalizedAssistance != null && normalizedAssistance.isNotEmpty) {
          formData.fields.add(MapEntry('assistance', normalizedAssistance));
        }
        if (hasProvidedDueDate) {
          formData.fields.add(MapEntry('dueDate', normalizedDueDate!));
        }
        if (normalizedDurationMinutes != null) {
          formData.fields.add(
            MapEntry(
              'durationMinutes',
              normalizedDurationMinutes.toString(),
            ),
          );
        }
        final hasDurationInMultipart =
            formData.fields.any((field) => field.key == 'durationMinutes');
        debugPrint(
          'durationMinutes present in multipart fields: $hasDurationInMultipart',
        );
        formData.files.add(
          MapEntry(
            'image',
            MultipartFile.fromBytes(
              imageBytes!,
              filename: safeFilename,
              contentType: MediaType.parse(mimeType),
            ),
          ),
        );

        debugPrint('Creating activity with multipart request');
        debugPrint(
          'Final therapist activity payload (multipart fields): ${Map<String, String>.fromEntries(formData.fields)}',
        );
        requestData = formData;
      } else {
        debugPrint('Creating activity with JSON request');
        debugPrint(
          'Final therapist activity payload (JSON): $basePayload',
        );
      }

      debugPrint('Creating activity as role=$role using $endpoint');

      final response = await _api.post(
        endpoint,
        data: requestData,
      );

      if (response is Map<String, dynamic>) {
        debugPrint('Activity created successfully');
        return response;
      }

      return {'success': false, 'message': 'Unexpected response'};
    } catch (e) {
      debugPrint('Error creating therapist activity: $e');
      if (e is DioException) {
        final status = e.response?.statusCode;
        final data = e.response?.data;
        String message = e.message ?? 'Request failed';

        if (data is Map<String, dynamic>) {
          final errors = data['errors'];
          if (errors is List && errors.isNotEmpty) {
            message = errors
                .map((err) {
                  if (err is Map<String, dynamic>) {
                    return (err['msg'] ?? err['message'] ?? err.toString())
                        .toString();
                  }
                  return err.toString();
                })
                .join(', ');
          } else {
            message = (data['message'] ?? data['error'] ?? message).toString();
          }
        } else if (data != null) {
          message = data.toString();
        }

        return {
          'success': false,
          'message': status != null
              ? 'Request failed ($status): $message'
              : message,
        };
      }
      return {'success': false, 'message': e.toString()};
    }
  }
  // ==================== ACTIVITY RETRIEVAL ====================

  /// Fetch activities for the current user based on role
  /// 
  /// Role mapping:
  /// - admin/superAdmin -> GET /api/admin/activities (ALL activities)
  /// - therapist -> GET /api/therapist/activities (only THEIR activities)
  /// - child -> GET /api/child/activities (only assigned to them)
  /// 
  /// Parameters:
  /// - role: User's role (admin, therapist, child, etc)
  /// 
  /// Response Format:
  /// {
  ///   success: boolean,
  ///   data: [{ _id, name, description, steps, createdBy, createdByRole, ... }],
  ///   total: number,
  ///   count: number
  /// }
  Future<List<dynamic>> fetchActivities({dynamic role}) async {
    try {
      String endpoint = '/api/admin/activities'; // Default to admin endpoint

      // Normalize the role string
      final roleStr = role is String ? role : role?.toString();
      final normalized = roleStr?.toLowerCase() ?? '';
      
      debugPrint('ðŸ” Fetching activities for role: $normalized');

      // Map role to correct endpoint
      if (normalized.contains('therapist')) {
        endpoint = '/api/therapist/activities';
        debugPrint('ðŸ“ Using therapist endpoint: $endpoint');
      } else if (normalized.contains('child')) {
        endpoint = '/api/child/activities';
        debugPrint('ðŸ“ Using child endpoint: $endpoint');
      } else if (normalized.contains('admin') || normalized.contains('superadmin')) {
        endpoint = '/api/admin/activities';
        debugPrint('ðŸ“ Using admin endpoint (ALL activities): $endpoint');
      } else {
        endpoint = '/api/admin/activities';
        debugPrint('âš ï¸ Unknown role, using admin endpoint: $endpoint');
      }

      final response = await _api.get(endpoint);
      if (endpoint == '/api/child/activities') {
        debugPrint('Activity response: $response');
        debugPrint('Child activities raw response: $response');
      }
      debugPrint('ðŸ“¦ Response type: ${response.runtimeType}');

      if (response is Map<String, dynamic>) {
        final data = response['data'];
        debugPrint('ðŸ“Š Data found: ${data is List ? (data as List).length : 0} activities');
        if (data is List) {
          debugPrint('âœ… Returning ${(data as List).length} activities');
          return data;
        }
        // Sometimes backend returns { activities: [...] }
        if (response['activities'] is List) {
          final activities = List<dynamic>.from(response['activities']);
          debugPrint('âœ… Returning ${activities.length} activities from "activities" field');
          return activities;
        }
        debugPrint('âš ï¸ No valid data field found, returning empty list');
        return [];
      } else if (response is List) {
        debugPrint('âœ… Direct list response: ${response.length} activities');
        return response;
      }

      debugPrint('âŒ Unexpected response format, returning empty list');
      return [];
    } catch (e) {
      debugPrint('âŒ Error fetching activities for role $role: $e');
      return [];
    }
  }

  Future<List<ActivityModel>> fetchActivityModels({dynamic role}) async {
    final roleStr = role is String ? role : role?.toString();
    final normalized = roleStr?.toLowerCase() ?? '';

    if (normalized.contains('child')) {
      const endpoint = '/api/child/activities';
      debugPrint('fetchActivityModels URL: $endpoint');

      final response = await _api.get(endpoint);
      debugPrint('fetchActivityModels child raw response: $response');

      List<dynamic> dataList = [];
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is List) {
          dataList = data;
        } else if (response['activities'] is List) {
          dataList = List<dynamic>.from(response['activities']);
        }
      } else if (response is List) {
        dataList = response;
      }

      final hasAssignmentShape = dataList.any((item) {
        if (item is! Map) return false;
        final map = Map<String, dynamic>.from(item);
        return map['assignmentId'] != null ||
            map['dueDate'] != null ||
            map['completionStatus'] != null;
      });

      debugPrint(
        'Child response assignment-shape: $hasAssignmentShape (count=${dataList.length})',
      );

      if (dataList.isNotEmpty && !hasAssignmentShape) {
        debugPrint(
          'Warning: child response does not look like assignment records.',
        );
      }

      return dataList
          .whereType<Map>()
          .map<ActivityModel>(
            (item) => ActivityModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }

    final response = await fetchActivities(role: role);
    return response
        .whereType<Map>()
        .map<ActivityModel>(
          (item) => ActivityModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  /// Fetch activity details
  /// 
  /// Endpoint: GET /activities/{activityId}
  /// 
  /// Parameters:
  /// - activityId: The ID of the activity
  /// 
  /// Response Format: Activity object with full details
  Future<Map<String, dynamic>> fetchActivityDetails(String activityId) async {
    try {
      final response = await _api.get('/activities/$activityId');
      
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is Map<String, dynamic>) return data;
        return response;
      }
      return {};
    } catch (e) {
      debugPrint('âŒ Error fetching activity details: $e');
      return {};
    }
  }

  /// Fetch all games/activities for the games library
  /// 
  /// Endpoint: GET /games/list
  /// 
  /// Response Format: List of game/activity objects
  Future<List<dynamic>> fetchAllGames() async {
    try {
      final response = await _api.get('/games/list');
      
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is List) return data;
        return [];
      } else if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      debugPrint('âŒ Error fetching games: $e');
      return [];
    }
  }

  /// Search games by name or category
  /// 
  /// Endpoint: GET /games/search?q={query}
  /// 
  /// Query Parameters:
  /// - q: Search query (game name, category, etc)
  /// 
  /// Response Format: List of matching game objects
  Future<List<dynamic>> searchGames(String query) async {
    try {
      final response = await _api.get('/games/search', queryParameters: {'q': query});
      
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is List) return data;
        return [];
      } else if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      debugPrint('âŒ Error searching games: $e');
      return [];
    }
  }

  /// Get game details with full information
  /// 
  /// Endpoint: GET /games/{gameId}
  /// 
  /// Parameters:
  /// - gameId: The ID of the game
  /// 
  /// Response Format: Full game object
  Future<Map<String, dynamic>> fetchGameDetails(String gameId) async {
    try {
      final response = await _api.get('/games/$gameId');
      
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is Map<String, dynamic>) return data;
        return response;
      }
      return {};
    } catch (e) {
      debugPrint('âŒ Error fetching game details: $e');
      return {};
    }
  }

  Future<List<dynamic>> fetchGameQuestions(String gameType) async {
    try {
      final response = await _api.get('/games/$gameType/questions');
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is List) return data;
      } else if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      debugPrint('âŒ Error fetching game questions ($gameType): $e');
      return [];
    }
  }

  static const String _pendingGameScoresKey = 'pending_game_scores';

  Future<void> _storePendingGameScore(Map<String, dynamic> payload) async {
    final prefs = await SharedPreferences.getInstance();
    final existingJson = prefs.getString(_pendingGameScoresKey);
    final queue = <Map<String, dynamic>>[];
    if (existingJson != null && existingJson.trim().isNotEmpty) {
      try {
        final parsed = jsonDecode(existingJson);
        if (parsed is List) {
          for (final item in parsed) {
            if (item is Map<String, dynamic>) queue.add(Map<String, dynamic>.from(item));
          }
        }
      } catch (_) {}
    }
    queue.add(payload);
    await prefs.setString(_pendingGameScoresKey, jsonEncode(queue));
  }

  Future<void> flushPendingGameScores() async {
    final prefs = await SharedPreferences.getInstance();
    final existingJson = prefs.getString(_pendingGameScoresKey);
    if (existingJson == null || existingJson.trim().isEmpty) return;

    List<dynamic> pending;
    try {
      final parsed = jsonDecode(existingJson);
      if (parsed is! List) return;
      pending = parsed;
    } catch (_) {
      return;
    }

    final remaining = <Map<String, dynamic>>[];
    for (final item in pending) {
      if (item is! Map) continue;
      try {
        final response = await _api.post('/games/score', data: item);
        final ok = response is Map<String, dynamic> && response['success'] == true;
        if (!ok) {
          remaining.add(Map<String, dynamic>.from(item.cast<String, dynamic>()));
        }
      } catch (_) {
        remaining.add(Map<String, dynamic>.from(item.cast<String, dynamic>()));
      }
    }

    if (remaining.isEmpty) {
      await prefs.remove(_pendingGameScoresKey);
    } else {
      await prefs.setString(_pendingGameScoresKey, jsonEncode(remaining));
    }
  }

  Future<bool> submitGameScore({
    required String childId,
    required String gameType,
    required int score,
    required num accuracy,
    required int timeSpent,
    int attempts = 0,
    int correctAnswers = 0,
  }) async {
    final payload = <String, dynamic>{
      'childId': childId,
      'gameType': gameType,
      'score': score,
      'accuracy': accuracy,
      'timeSpent': timeSpent,
      'attempts': attempts,
      'correctAnswers': correctAnswers,
      'timestamp': DateTime.now().toIso8601String(),
    };

    try {
      await flushPendingGameScores();
      final response = await _api.post('/games/score', data: payload);
      final success = response is Map<String, dynamic> && response['success'] == true;
      if (!success) {
        await _storePendingGameScore(payload);
      }
      return success;
    } catch (e) {
      debugPrint('âŒ Error submitting game score ($gameType): $e');
      await _storePendingGameScore(payload);
      return false;
    }
  }

  // ==================== ACTIVITY STATUS & UPDATES ====================

  /// Update activity status
  /// 
  /// Endpoint: PUT /activities/{activityId}
  /// 
  /// Request Body:
  /// {
  ///   status: string (scheduled, completed, cancelled, etc),
  ///   notes: string (optional)
  /// }
  /// 
  /// Response Format: { success: boolean }
  Future<bool> updateActivityStatus({
    required String activityId,
    required String status,
    String? notes,
  }) async {
    try {
      debugPrint('ðŸ“ Updating activity status: $activityId -> $status');
      
      final body = {
        'status': status,
        if (notes != null) 'notes': notes,
      };

      final response = await _api.put('/activities/$activityId', data: body);
      
      if (response is Map<String, dynamic>) {
        return response['success'] ?? false;
      }
      return false;
    } catch (e) {
      debugPrint('âŒ Error updating activity status: $e');
      return false;
    }
  }

  /// Delete an activity (therapist endpoint)
  /// 
  /// Endpoint: DELETE /api/therapist/activities/{activityId}
  /// 
  /// Parameters:
  /// - activityId: The ID of the activity to delete
  /// 
  /// Response Format:
  /// {
  ///   success: boolean,
  ///   message: string,
  ///   deletedCount: number
  /// }
  Future<bool> deleteActivity(String activityId) async {
    try {
      _lastDeleteStatusCode = null;
      debugPrint('ðŸ—‘ï¸ Deleting activity with ID: $activityId');
      
      final response = await _api.delete('/api/therapist/activities/$activityId');
      
      debugPrint('ðŸ“¦ Delete response: $response');
      
      if (response is Map<String, dynamic>) {
        final statusCode = response['statusCode'] ?? response['status'];
        if (statusCode is int) {
          _lastDeleteStatusCode = statusCode;
        }
        final success = response['success'] ?? false;
        debugPrint(success ? 'âœ… Delete successful' : 'âŒ Delete failed');
        return success;
      }
      
      debugPrint('âš ï¸ Unexpected response format');
      return false;
    } catch (e) {
      debugPrint('âŒ Error deleting activity: $e');
      if (e is DioException) {
        _lastDeleteStatusCode = e.response?.statusCode;
        debugPrint('   Status: ${e.response?.statusCode}');
        debugPrint('   Data: ${e.response?.data}');
      }
      return false;
    }
  }

  // ==================== SUBMISSIONS ====================

  /// Fetch submissions (therapist - view all submissions from their children)
  /// 
  /// Endpoint: GET /api/therapist/submissions
  /// 
  /// Response Format: List of submission objects
  /// [{
  ///   _id: ObjectId,
  ///   assignmentId: ObjectId,
  ///   childId: { _id, Name, email },
  ///   activityId: ObjectId,
  ///   completionVideoUrl: string,
  ///   completedDate: datetime,
  ///   feedback: string,
  ///   score: number
  /// }]
  Future<List<dynamic>> fetchTherapistSubmissions() async {
    try {
      debugPrint('ðŸ“¥ Fetching therapist submissions');
      
      final response = await _api.get('/api/therapist/submissions');
      
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is List) return data;
        return [];
      } else if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      debugPrint('âŒ Error fetching therapist submissions: $e');
      return [];
    }
  }

  Future<bool> approveTherapistSubmission({
    required String assignmentId,
  }) async {
    try {
      final response = await _api.put(
        '/api/therapist/activities/$assignmentId/approve',
      );

      if (response is Map<String, dynamic>) {
        return response['success'] == true;
      }
      return false;
    } catch (e) {
      if (e is DioException) {
        final status = e.response?.statusCode;
        final data = e.response?.data;
        final message = data is Map
            ? (data['message'] ?? data.toString()).toString()
            : (data?.toString() ?? e.message ?? 'Approval failed');
        throw Exception('Approval failed ($status): $message');
      }
      rethrow;
    }
  }

  /// Submit a completed activity (child marks complete)
  /// 
  /// Endpoint: PUT /api/child/activities/{assignmentId}/submit
  /// 
  /// Request Body:
  /// {
  ///   videoUrl: string
  /// }
  /// 
  /// Response Format: { success: boolean }
  Future<bool> submitChildActivity({
    required String assignmentId,
    required String videoUrl,
  }) async {
    try {
      debugPrint('âœ… Submitting activity: $assignmentId');
      
      final body = <String, dynamic>{
        'videoUrl': videoUrl,
      };

      final response = await _api.put(
        '/api/child/activities/$assignmentId/submit',
        data: body,
      );
      
      if (response is Map<String, dynamic>) return response['success'] ?? false;
      return false;
    } catch (e) {
      debugPrint('âŒ Error submitting activity $assignmentId: $e');
      return false;
    }
  }

  // ==================== VIDEO UPLOADS ====================

  Future<bool> uploadActivityVideo({
    required String assignmentId,
    required File videoFile,
  }) async {
    try {
      if (!await videoFile.exists()) {
        throw Exception('Selected video file was not found');
      }

      final filename = videoFile.path.split(RegExp(r'[\\/]')).last;
      final contentType = lookupMimeType(videoFile.path) ?? 'video/mp4';
      final multipartFile = await MultipartFile.fromFile(
        videoFile.path,
        filename: filename,
        contentType: MediaType.parse(contentType),
      );

      final formData = FormData.fromMap({'videoFile': multipartFile});
      final response = await _api.post(
        '/api/child/activities/$assignmentId/upload',
        data: formData,
      );

      if (response is Map<String, dynamic>) {
        return response['success'] == true;
      }
      return false;
    } catch (e) {
      if (e is DioException) {
        final status = e.response?.statusCode;
        final data = e.response?.data;
        final message = data is Map
            ? (data['message'] ?? data.toString()).toString()
            : (data?.toString() ?? e.message ?? 'Upload failed');
        throw Exception('Upload failed ($status): $message');
      }
      rethrow;
    }
  }

  /// Upload a child activity video
  /// 
  /// Endpoint: POST /api/child/activities/{assignmentId}/upload
  /// 
  /// Request Body (FormData):
  /// {
  ///   videoFile: File
  /// }
  /// 
  /// Parameters:
  /// - assignmentId: The assignment ID
  /// - bytes: Video file bytes
  /// - filename: Name of the video file
  /// - contentType: MIME type (e.g., video/mp4)
  /// - onSendProgress: Progress callback (current, total)
  /// 
  /// Response Format: { success: boolean, url: string }
  Future<String?> uploadChildVideo({
    required String assignmentId,
    required List<int> bytes,
    required String filename,
    String? contentType,
    Function(int, int)? onSendProgress,
  }) async {
    try {
      debugPrint('ðŸŽ¥ Uploading video for assignment: $assignmentId');
      
      MultipartFile multipartFile;
      if (contentType != null) {
        multipartFile = MultipartFile.fromBytes(
          bytes,
          filename: filename,
          contentType: MediaType.parse(contentType),
        );
      } else {
        multipartFile = MultipartFile.fromBytes(bytes, filename: filename);
      }

      final formData = FormData.fromMap({'videoFile': multipartFile});

      final response = await _api.post(
        '/api/child/activities/$assignmentId/upload',
        data: formData,
      );
      
      if (response is Map<String, dynamic> && response['success'] == true) {
        debugPrint('âœ… Video uploaded successfully');
        return response['url'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('âŒ Error uploading video for assignment $assignmentId: $e');
      if (e is DioException) {
        final status = e.response?.statusCode;
        final data = e.response?.data;
        final msg = data is Map ? (data['message'] ?? data.toString()) : data?.toString() ?? e.message;
        throw Exception('Upload failed: $status - $msg');
      }
      throw Exception(e.toString());
    }
  }

  /// Upload a child activity video and submit it in a single request
  /// 
  /// Endpoint: PUT /api/child/activities/{assignmentId}/submit
  /// 
  /// Request Body (FormData):
  /// {
  ///   video: File
  /// }
  /// 
  /// Parameters:
  /// - assignmentId: The assignment ID
  /// - bytes: Video file bytes
  /// - filename: Name of the video file
  /// - contentType: MIME type (e.g., video/mp4)
  /// - onSendProgress: Progress callback (current, total)
  /// 
  /// Response Format: { success: boolean, url: string }
  @Deprecated(
    'Child video upload flow should use uploadActivityVideo() and POST /api/child/activities/:assignmentId/upload.',
  )
  Future<String?> uploadAndSubmitChildVideo({
    required String assignmentId,
    required List<int> bytes,
    required String filename,
    String? contentType,
    Function(int, int)? onSendProgress,
  }) async {
    try {
      debugPrint('ðŸŽ¥ Uploading and submitting video for assignment: $assignmentId');
      
      MultipartFile multipartFile;
      if (contentType != null) {
        multipartFile = MultipartFile.fromBytes(
          bytes,
          filename: filename,
          contentType: MediaType.parse(contentType),
        );
      } else {
        multipartFile = MultipartFile.fromBytes(bytes, filename: filename);
      }

      final formData = FormData.fromMap({'video': multipartFile});

      final response = await _api.put(
        '/api/child/activities/$assignmentId/submit',
        data: formData,
      );
      
      if (response is Map<String, dynamic> && response['success'] == true) {
        debugPrint('âœ… Video uploaded and submitted successfully');
        return response['url'] as String?;
      }

      return null;
    } catch (e) {
      debugPrint('âŒ Error submitting video for assignment $assignmentId: $e');
      if (e is DioException) {
        final status = e.response?.statusCode;
        final data = e.response?.data;
        final msg = data is Map ? (data['message'] ?? data.toString()) : data?.toString() ?? e.message;
        throw Exception('Submit failed: $status - $msg');
      }
      throw Exception(e.toString());
    }
  }
}


