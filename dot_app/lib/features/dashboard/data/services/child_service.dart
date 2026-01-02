import 'package:dot_app/shared/services/api_service.dart';

class ChildService {
  final ApiService _apiService = ApiService();

  // Fetch all children
  Future<List<dynamic>> fetchChildren() async {
    try {
      // Backend call: GET /children/list
      // Expected response: [
      //   {
      //     "id": "child_001",
      //     "name": "Emma",
      //     "age": 8,
      //     "gender": "Female",
      //     "grade": "Grade 2",
      //     "parentName": "Sarah Johnson",
      //     "parentContact": "+1-555-0201"
      //   },
      //   ...
      // ]

      final response = await _apiService.get('/children/list');
      return response.isNotEmpty ? response : [];
    } catch (e) {
      print('Error fetching children: $e');
      return [];
    }
  }

  // Create new child
  Future<Map<String, dynamic>> createChild({
    required String name,
    required int age,
    required String gender,
    required String grade,
    required String parentName,
    required String parentContact,
  }) async {
    try {
      // Backend call: POST /children/create
      // Expected request: {
      //   "name": "Emma",
      //   "age": 8,
      //   "gender": "Female",
      //   "grade": "Grade 2",
      //   "parentName": "Sarah Johnson",
      //   "parentContact": "+1-555-0201"
      // }
      // Expected response: {
      //   "id": "child_001",
      //   "name": "Emma",
      //   "message": "Child created successfully"
      // }

      final data = {
        'name': name,
        'age': age,
        'gender': gender,
        'grade': grade,
        'parentName': parentName,
        'parentContact': parentContact,
      };

      final response = await _apiService.post('/children/create', data: data);
      return response is Map<String, dynamic> ? response : {};
    } catch (e) {
      print('Error creating child: $e');
      return {};
    }
  }

  // Update child by ID
  Future<Map<String, dynamic>> updateChild({
    required String childId,
    required String name,
    required int age,
    required String gender,
    required String grade,
    required String parentName,
    required String parentContact,
  }) async {
    try {
      // Backend call: PUT /children/{id}
      // Expected request: {
      //   "name": "Emma",
      //   "age": 8,
      //   "gender": "Female",
      //   "grade": "Grade 2",
      //   "parentName": "Sarah Johnson",
      //   "parentContact": "+1-555-0201"
      // }
      // Expected response: {
      //   "id": "child_001",
      //   "message": "Child updated successfully"
      // }

      final data = {
        'name': name,
        'age': age,
        'gender': gender,
        'grade': grade,
        'parentName': parentName,
        'parentContact': parentContact,
      };

      final response = await _apiService.put('/children/$childId', data: data);
      return response is Map<String, dynamic> ? response : {};
    } catch (e) {
      print('Error updating child: $e');
      return {};
    }
  }

  // Delete child by ID
  Future<bool> deleteChild(String childId) async {
    try {
      // Backend call: DELETE /children/{id}
      // Expected response: {
      //   "message": "Child deleted successfully"
      // }

      await _apiService.delete('/children/$childId');
      return true;
    } catch (e) {
      print('Error deleting child: $e');
      return false;
    }
  }

  // Fetch child details by ID
  Future<Map<String, dynamic>> fetchChildDetails(String childId) async {
    try {
      // Backend call: GET /children/{id}
      // Expected response: {
      //   "id": "child_001",
      //   "name": "Emma",
      //   "age": 8,
      //   "gender": "Female",
      //   "grade": "Grade 2",
      //   "parentName": "Sarah Johnson",
      //   "parentContact": "+1-555-0201",
      //   "therapistsAssigned": 2,
      //   "activeSessions": 3,
      //   "progressPercentage": 65
      // }

      final response = await _apiService.get('/children/$childId');
      return response is Map<String, dynamic> ? response : {};
    } catch (e) {
      print('Error fetching child details: $e');
      return {};
    }
  }

  // Search children
  Future<List<dynamic>> searchChildren(String query) async {
    try {
      // Backend call: GET /children/search?q=query
      // Expected response: [
      //   {
      //     "id": "child_001",
      //     "name": "Emma",
      //     ...
      //   }
      // ]

      final response = await _apiService.get(
        '/children/search',
        queryParameters: {'q': query},
      );
      return response.isNotEmpty ? response : [];
    } catch (e) {
      print('Error searching children: $e');
      return [];
    }
  }

  // Fetch child's progress
  Future<Map<String, dynamic>> fetchChildProgress(String childId) async {
    try {
      // Backend call: GET /children/{id}/progress
      // Expected response: {
      //   "childId": "child_001",
      //   "progressPercentage": 65,
      //   "sessionsCompleted": 15,
      //   "improvementAreas": ["Speech clarity", "Listening skills"],
      //   "lastSessionDate": "2025-12-09"
      // }

      final response = await _apiService.get('/children/$childId/progress');
      return response is Map<String, dynamic> ? response : {};
    } catch (e) {
      print('Error fetching child progress: $e');
      return {};
    }
  }
}
