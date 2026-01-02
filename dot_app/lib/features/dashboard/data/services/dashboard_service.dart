import 'package:dot_app/shared/services/api_service.dart';

/// Dashboard Service - Backend Connectivity
/// This service handles all dashboard-related API calls
/// 
/// ═══════════════════════════════════════════════════════════════════
/// 🔗 BACKEND DEVELOPER - DASHBOARD ENDPOINTS
/// ═══════════════════════════════════════════════════════════════════
/// 
/// BASE API URL: http://localhost:3000  (from api_service.dart)
/// 
/// API ENDPOINTS NEEDED:
/// 1. GET /dashboard/stats
/// 2. GET /dashboard/recent-activity
/// 3. GET /dashboard/search (optional)
/// 4. GET /dashboard/map (optional)
/// 
/// ═══════════════════════════════════════════════════════════════════
class DashboardService {
  final ApiService _api = ApiService();

  /// Fetch dashboard statistics from backend
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  /// ENDPOINT: GET /dashboard/stats
  /// Full URL: {BASE_URL}/dashboard/stats
  /// Example: http://localhost:3000/dashboard/stats
  /// ═══════════════════════════════════════════════════════════════════
  /// 
  /// Headers required:
  ///   Content-Type: application/json
  ///   Accept: application/json
  ///   Authorization: Bearer {token}
  /// 
  /// RESPONSE FORMAT (Success):
  /// {
  ///   "success": true,
  ///   "data": {
  ///     "totalTherapist": 20,
  ///     "childrenEnrolled": 40,
  ///     "activeHomeProgram": 35,
  ///     "pendingHomeProgram": 20
  ///   }
  /// }
  /// 
  /// HTTP Status Codes:
  ///   200: Success
  ///   401: Unauthorized (missing/invalid token)
  ///   500: Server error
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> fetchStats() async {
    try {
      final data = await _api.get('/dashboard/stats');
      if (data is Map<String, dynamic>) return data;
      return {};
    } catch (e) {
      // On error, return empty map — UI will show defaults
      print('Error fetching dashboard stats: $e');
      return {};
    }
  }

  /// Fetch recent activity list from backend
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  /// ENDPOINT: GET /dashboard/recent-activity
  /// Full URL: {BASE_URL}/dashboard/recent-activity
  /// Example: http://localhost:3000/dashboard/recent-activity
  /// ═══════════════════════════════════════════════════════════════════
  /// 
  /// Headers required:
  ///   Content-Type: application/json
  ///   Accept: application/json
  ///   Authorization: Bearer {token}
  /// 
  /// Query Parameters (optional):
  ///   limit: number of recent activities to return (default: 10)
  ///   offset: pagination offset (default: 0)
  /// 
  /// RESPONSE FORMAT (Success):
  /// {
  ///   "success": true,
  ///   "data": [
  ///     {
  ///       "id": "act_001",
  ///       "text": "Therapist Jane updated therapy program",
  ///       "timestamp": "2025-08-18T10:30:00Z",
  ///       "type": "update"
  ///     },
  ///     {
  ///       "id": "act_002",
  ///       "text": "Child Alex completed 3 new activities",
  ///       "timestamp": "2025-08-18T09:15:00Z",
  ///       "type": "completion"
  ///     }
  ///   ]
  /// }
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  Future<List<dynamic>> fetchRecentActivity() async {
    try {
      final data = await _api.get('/dashboard/recent-activity');
      if (data is List) return data;
      // Try extracting data array from response object
      if (data is Map<String, dynamic> && data['data'] is List) {
        return data['data'];
      }
      return [];
    } catch (e) {
      print('Error fetching recent activity: $e');
      return [];
    }
  }

  /// Search dashboard content (server-side search)
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  /// ENDPOINT: GET /dashboard/search
  /// Full URL: {BASE_URL}/dashboard/search?q=query_string
  /// Example: http://localhost:3000/dashboard/search?q=john
  /// ═══════════════════════════════════════════════════════════════════
  /// 
  /// Headers required:
  ///   Content-Type: application/json
  ///   Accept: application/json
  ///   Authorization: Bearer {token}
  /// 
  /// Query Parameters (required):
  ///   q: search query string
  /// 
  /// RESPONSE FORMAT (Success):
  /// {
  ///   "success": true,
  ///   "data": [
  ///     {
  ///       "id": "result_001",
  ///       "type": "child",
  ///       "name": "John Doe",
  ///       "text": "Search result text"
  ///     }
  ///   ]
  /// }
  /// 
  /// NOTE: This endpoint is optional. If not implemented, return empty list.
  /// ═══════════════════════════════════════════════════════════════════
  Future<List<dynamic>> search(String query) async {
    try {
      final data = await _api.get('/dashboard/search', queryParameters: {'q': query});
      if (data is List) return data;
      if (data is Map<String, dynamic> && data['data'] is List) {
        return data['data'];
      }
      return [];
    } catch (e) {
      print('Error searching dashboard: $e');
      return [];
    }
  }

  /// Fetch map data or coordinates for rendering markers
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  /// ENDPOINT: GET /dashboard/map
  /// Full URL: {BASE_URL}/dashboard/map
  /// Example: http://localhost:3000/dashboard/map
  /// ═══════════════════════════════════════════════════════════════════
  /// 
  /// Headers required:
  ///   Content-Type: application/json
  ///   Accept: application/json
  ///   Authorization: Bearer {token}
  /// 
  /// RESPONSE FORMAT (Success):
  /// {
  ///   "success": true,
  ///   "data": {
  ///     "centerLat": 37.7749,
  ///     "centerLng": -122.4194,
  ///     "zoom": 12,
  ///     "markers": [
  ///       {
  ///         "id": "marker_001",
  ///         "lat": 37.7749,
  ///         "lng": -122.4194,
  ///         "title": "Location Name",
  ///         "type": "therapist"
  ///       }
  ///     ]
  ///   }
  /// }
  /// 
  /// NOTE: This endpoint is optional. If not implemented, return empty map.
  /// ═══════════════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> fetchMapData() async {
    try {
      final data = await _api.get('/dashboard/map');
      if (data is Map<String, dynamic>) return data;
      if (data is Map<String, dynamic> && data['data'] is Map) {
        return data['data'];
      }
      return {};
    } catch (e) {
      print('Error fetching map data: $e');
      return {};
    }
  }
}
