import 'package:dot_app/shared/services/api_service.dart';

class TherapistService {
  final ApiService _apiService = ApiService();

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

      final response = await _apiService.get('/therapists/list');
      return response.isNotEmpty ? response : [];
    } catch (e) {
      print('Error fetching therapists: $e');
      return [];
    }
  }

  // Create new therapist
  Future<Map<String, dynamic>> createTherapist({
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

      final response = await _apiService.post('/therapists/create', data: data);
      return response is Map<String, dynamic> ? response : {};
    } catch (e) {
      print('Error creating therapist: $e');
      return {};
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

      final response = await _apiService.put('/therapists/$therapistId', data: data);
      return response is Map<String, dynamic> ? response : {};
    } catch (e) {
      print('Error updating therapist: $e');
      return {};
    }
  }

  // Delete therapist by ID
  Future<bool> deleteTherapist(String therapistId) async {
    try {
      // Backend call: DELETE /therapists/{id}
      // Expected response: {
      //   "message": "Therapist deleted successfully"
      // }

      await _apiService.delete('/therapists/$therapistId');
      return true;
    } catch (e) {
      print('Error deleting therapist: $e');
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

      final response = await _apiService.get('/therapists/$therapistId');
      return response is Map<String, dynamic> ? response : {};
    } catch (e) {
      print('Error fetching therapist details: $e');
      return {};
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
        '/therapists/search',
        queryParameters: {'q': query},
      );
      return response.isNotEmpty ? response : [];
    } catch (e) {
      print('Error searching therapists: $e');
      return [];
    }
  }
}
