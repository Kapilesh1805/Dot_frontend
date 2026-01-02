import 'package:dot_app/shared/services/api_service.dart';

class ActivityService {
  final ApiService _api = ApiService();

  /// Fetch activity schedules from backend
  /// Backend Endpoint: GET /activities/schedule
  /// Expected response format:
  /// {
  ///   "success": true,
  ///   "data": [
  ///     {
  ///       "id": "act_001",
  ///       "childName": "John Doe",
  ///       "therapistName": "Dr. Smith",
  ///       "time": "08:00 AM",
  ///       "status": "scheduled",
  ///       "color": "#FF6B6B"
  ///     },
  ///     {
  ///       "id": "act_002",
  ///       "childName": "Jane Smith",
  ///       "therapistName": "Dr. Johnson",
  ///       "time": "10:00 AM",
  ///       "status": "scheduled",
  ///       "color": "#4ECDC4"
  ///     }
  ///   ]
  /// }
  ///
  /// Headers: Authorization: Bearer {token}
  /// Update the endpoint to match your backend.
  Future<List<dynamic>> fetchActivitySchedules() async {
    try {
      final response = await _api.get('/activities/schedule');
      
      // Handle response structure
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is List) return data;
        return [];
      } else if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      print('Error fetching activity schedules: $e');
      // On error, return empty list — UI will show defaults
      return [];
    }
  }

  /// Fetch activity statistics from backend
  /// Backend Endpoint: GET /activities/stats
  /// Expected response format:
  /// {
  ///   "success": true,
  ///   "data": {
  ///     "totalTherapist": 20,
  ///     "childrenEnrolled": 40,
  ///     "activeProgram": 35,
  ///     "pendingProgram": 20
  ///   }
  /// }
  ///
  /// Headers: Authorization: Bearer {token}
  /// Update the endpoint to match your backend.
  Future<Map<String, int>> fetchActivityStats() async {
    try {
      final response = await _api.get('/activities/stats');
      
      // Handle response structure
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
      print('Error fetching activity stats: $e');
      // On error, return empty map — UI will show defaults
      return {};
    }
  }

  /// Create a new activity session
  /// Backend Endpoint: POST /activities/create
  /// Request body:
  /// {
  ///   "childId": "child_123",
  ///   "therapistId": "therapist_123",
  ///   "sessionTime": "2025-08-18T08:00:00Z",
  ///   "activityType": "therapy",
  ///   "notes": "Session notes here"
  /// }
  /// Expected response:
  /// {
  ///   "success": true,
  ///   "message": "Activity created successfully",
  ///   "data": {
  ///     "id": "act_001"
  ///   }
  /// }
  ///
  /// Headers: Authorization: Bearer {token}
  Future<bool> createActivity({
    required String childId,
    required String therapistId,
    required String sessionTime,
    required String activityType,
    String? notes,
  }) async {
    try {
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
      print('Error creating activity: $e');
      return false;
    }
  }

  /// Update activity status
  /// Backend Endpoint: PUT /activities/{activityId}
  /// Request body:
  /// {
  ///   "status": "completed",
  ///   "notes": "Session completed successfully"
  /// }
  /// Expected response:
  /// {
  ///   "success": true,
  ///   "message": "Activity updated successfully"
  /// }
  ///
  /// Headers: Authorization: Bearer {token}
  Future<bool> updateActivityStatus({
    required String activityId,
    required String status,
    String? notes,
  }) async {
    try {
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
      print('Error updating activity status: $e');
      return false;
    }
  }

  /// Delete an activity
  /// Backend Endpoint: DELETE /activities/{activityId}
  /// Expected response:
  /// {
  ///   "success": true,
  ///   "message": "Activity deleted successfully"
  /// }
  ///
  /// Headers: Authorization: Bearer {token}
  Future<bool> deleteActivity(String activityId) async {
    try {
      final response = await _api.delete('/activities/$activityId');
      
      if (response is Map<String, dynamic>) {
        return response['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error deleting activity: $e');
      return false;
    }
  }

  /// Fetch activity details
  /// Backend Endpoint: GET /activities/{activityId}
  /// Expected response:
  /// {
  ///   "success": true,
  ///   "data": {
  ///     "id": "act_001",
  ///     "childName": "John Doe",
  ///     "therapistName": "Dr. Smith",
  ///     "time": "08:00 AM",
  ///     "status": "scheduled",
  ///     "color": "#FF6B6B",
  ///     "notes": "Session details"
  ///   }
  /// }
  ///
  /// Headers: Authorization: Bearer {token}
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
      print('Error fetching activity details: $e');
      return {};
    }
  }

  /// Fetch all games/activities for the games library
  /// Backend Endpoint: GET /games/list
  /// Expected response format:
  /// {
  ///   "success": true,
  ///   "data": [
  ///     {
  ///       "id": "game_001",
  ///       "name": "CLAY LETTERS",
  ///       "image": "assets/images/clay_letters.png",
  ///       "category": "Fine Motor",
  ///       "description": "Learning letters with clay",
  ///       "difficulty": "Easy",
  ///       "ageGroup": "3-5",
  ///       "duration": 15,
  ///       "benefits": ["Hand coordination", "Letter recognition"]
  ///     }
  ///   ]
  /// }
  ///
  /// Headers: Authorization: Bearer {token}
  /// Update the endpoint to match your backend.
  Future<List<dynamic>> fetchAllGames() async {
    try {
      final response = await _api.get('/games/list');
      
      // Handle response structure
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is List) return data;
        return [];
      } else if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      print('Error fetching games: $e');
      // On error, return empty list — UI will show defaults
      return [];
    }
  }

  /// Search games by name or category
  /// Backend Endpoint: GET /games/search?q=query
  /// Expected response format:
  /// {
  ///   "success": true,
  ///   "data": [
  ///     {
  ///       "id": "game_001",
  ///       "name": "CLAY LETTERS",
  ///       "image": "assets/images/clay_letters.png",
  ///       "category": "Fine Motor",
  ///       "description": "Learning letters with clay"
  ///     }
  ///   ]
  /// }
  ///
  /// Headers: Authorization: Bearer {token}
  Future<List<dynamic>> searchGames(String query) async {
    try {
      final response = await _api.get('/games/search', queryParameters: {'q': query});
      
      // Handle response structure
      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is List) return data;
        return [];
      } else if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      print('Error searching games: $e');
      return [];
    }
  }

  /// Get game details with full information
  /// Backend Endpoint: GET /games/{gameId}
  /// Expected response format:
  /// {
  ///   "success": true,
  ///   "data": {
  ///     "id": "game_001",
  ///     "name": "CLAY LETTERS",
  ///     "image": "assets/images/clay_letters.png",
  ///     "category": "Fine Motor",
  ///     "description": "Learning letters with clay",
  ///     "difficulty": "Easy",
  ///     "ageGroup": "3-5",
  ///     "duration": 15,
  ///     "benefits": ["Hand coordination", "Letter recognition"],
  ///     "instructions": "Step-by-step guide for therapist",
  ///     "materials": ["Clay", "Letter molds"]
  ///   }
  /// }
  ///
  /// Headers: Authorization: Bearer {token}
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
      print('Error fetching game details: $e');
      return {};
    }
  }
}
