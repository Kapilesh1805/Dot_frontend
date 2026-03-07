import 'package:flutter/foundation.dart';
import 'package:dot_app/core/utils/activity_status.dart';
import '../services/therapist_service.dart';
import '../services/child_service.dart';
import '../services/activity_service.dart';

class TherapistChildProvider with ChangeNotifier {
  List<Map<String, dynamic>> _therapists = [];
  List<Map<String, dynamic>> _children = [];
  List<Map<String, dynamic>> _activities = [];
  List<Map<String, dynamic>> _missedActivities = [];
  String? _therapistName;
  bool _isLoading = false;
  bool _isCreatingChild = false;

  List<Map<String, dynamic>> get therapists => _therapists;
  List<Map<String, dynamic>> get children => _children;
  List<Map<String, dynamic>> get activities => _activities;
  List<Map<String, dynamic>> get missedActivities => _missedActivities;
  String? get therapistName => _therapistName;
  bool get isLoading => _isLoading;

  // Check if all children have completed their activities
  bool allChildrenCompletedActivities() {
    return _missedActivities.isEmpty;
  }

  // Load missing activities for children assigned to the therapist
  Future<void> loadMissingActivities(String therapistId) async {
    try {
      debugPrint('loadMissingActivities called with therapistId: $therapistId');
      _isLoading = true;
      notifyListeners();

      final service = ChildService();
      final children = await service.fetchChildrenByTherapist();
      debugPrint('Children fetched: $children');

      _children = List<Map<String, dynamic>>.from(
        children.map((e) => Map<String, dynamic>.from(e)),
      );

      _missedActivities = _children.expand((child) {
        final assignments = child['activityAssignments'] as List<dynamic>? ?? [];
        return assignments
            .where((assignment) =>
                normalizeActivityStatus(
                  (assignment['completionStatus'] ?? assignment['status'])?.toString(),
                ) !=
                ActivityStatus.completed)
            .map((assignment) => {
              'childName': child['name'],
              'activityName': assignment['activityName'],
            });
      }).toList();

      debugPrint('Updated _missedActivities: $_missedActivities');
    } catch (e) {
      debugPrint('Error loading missed activities: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch therapist name
  Future<void> fetchTherapistName(String therapistId) async {
    try {
      final service = TherapistService();
      _therapistName = await service.fetchTherapistName(therapistId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching therapist name: $e');
    }
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _loadTherapists();
      await _loadChildren();
    } catch (e) {
      debugPrint('Error during initialization: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadTherapists() async {
    try {
      final service = TherapistService();
      final list = await service.fetchTherapists();
      _therapists = List<Map<String, dynamic>>.from(list.map((e) => Map<String, dynamic>.from(e)));
    } catch (e) {
      debugPrint('Error loading therapists: $e');
    }
  }

  Future<void> _loadChildren() async {
    try {
      final service = ChildService();
      final list = await service.fetchChildren();
      _children = List<Map<String, dynamic>>.from(
        list.map((e) => Map<String, dynamic>.from(e)),
      );
    } catch (e) {
      debugPrint('Error loading children: $e');
    }
  }

  // Load children based on role
  Future<void> loadChildrenByRole({String? role, String? userId}) async {
    try {
      debugPrint('🔍 loadChildrenByRole - role: $role, userId: $userId');
      _isLoading = true;
      notifyListeners();

      final service = ChildService();
      final fetchedChildren = await service.fetchChildrenByRole(role: role, userId: userId);
      _children = List<Map<String, dynamic>>.from(
        fetchedChildren.map((e) => Map<String, dynamic>.from(e)),
      );
      
      debugPrint('✅ Loaded ${_children.length} children for role: $role');
      print('\u{1F50D} Therapist children refreshed');
      print('\u{1F50D} Current children length: ${_children.length}');
    } catch (e) {
      debugPrint('❌ Error loading children by role: $e');
      _children = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTherapistDashboard(String therapistId) async {
    _isLoading = true;
    notifyListeners();
    debugPrint('Loading therapist dashboard for ID: $therapistId');

    try {
      // Fetch therapist name
      final therapist = _therapists.firstWhere(
        (t) => t['id'] == therapistId,
        orElse: () {
          debugPrint('Therapist not found for ID: $therapistId');
          return {};
        },
      );
      _therapistName = therapist['name'] ?? 'Therapist';
      debugPrint('Therapist name loaded: $_therapistName');

      // Filter children assigned to the therapist
      final assignedChildren = _children.where((child) => child['assignedTherapistId'] == therapistId).toList();
      debugPrint('Assigned children count: ${assignedChildren.length}');

      // Build activities list
      _activities = assignedChildren.expand((child) {
        final assignments = child['activityAssignments'] as List<dynamic>? ?? [];
        return assignments.map((assignment) => {
          'activityName': assignment['activityName'] ?? 'Unnamed Activity',
        }).toList();
      }).toList().cast<Map<String, dynamic>>();
      debugPrint('Activities loaded: ${_activities.length}');

      // Build missed activities list
      _missedActivities = assignedChildren.expand((child) {
        final assignments = child['activityAssignments'] as List<dynamic>? ?? [];
        return assignments
            .where((assignment) =>
                normalizeActivityStatus(
                  (assignment['completionStatus'] ?? assignment['status'])?.toString(),
                ) !=
                ActivityStatus.completed)
            .map((assignment) => {
              'childName': child['name'] ?? 'Unknown Child',
              'activityName': assignment['activityName'] ?? 'Unnamed Activity',
            }).toList();
      }).toList().cast<Map<String, dynamic>>();
      debugPrint('Missed activities loaded: ${_missedActivities.length}');
    } catch (e) {
      debugPrint('Error loading therapist dashboard: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
      debugPrint('Dashboard loading complete.');
    }
  }

  Future<void> loadTherapistsFromServer() async {
    await _loadTherapists();
  }

  Future<void> loadChildrenFromServer() async {
    await _loadChildren();
  }

  Future<bool> assignChildToTherapist({
    required String childId,
    required String therapistId,
    bool withActivities = false,
  }) async {
    try {
      final childIndex = _children.indexWhere((child) => child['id'] == childId);
      if (childIndex != -1) {
        _children[childIndex]['assignedTherapistId'] = therapistId;
        if (withActivities) {
          _children[childIndex]['activityAssignments'] = [];
        }
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error assigning child to therapist: $e');
      return false;
    }
  }

  Future<void> addActivity(Map<String, dynamic> activity) async {
    try {
      _activities.add(activity);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding activity: $e');
    }
  }

  Future<void> removeActivity(String activityName) async {
    try {
      _activities.removeWhere((activity) => activity['activityName'] == activityName);
      notifyListeners();
    } catch (e) {
      debugPrint('Error removing activity: $e');
    }
  }

  Future<void> updateChildById(String childId, Map<String, dynamic> updatedChild) async {
    try {
      final childIndex = _children.indexWhere((child) => child['id'] == childId);
      if (childIndex != -1) {
        _children[childIndex] = updatedChild;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating child by ID: $e');
    }
  }

  Future<void> updateChild(Map<String, dynamic> updatedChild) async {
    try {
      // Extract the child ID - handle different possible field names
      final childId = (updatedChild['id'] ?? updatedChild['_id'] ?? updatedChild['Id'])?.toString();
      
      if (childId == null || childId.isEmpty) {
        debugPrint('Error: Child ID is null or empty');
        return;
      }

      debugPrint('Updating child with ID: $childId');
      
      // Call the service to update the child
      final service = ChildService();
      final result = await service.updateChild(
        childId: childId,
        name: updatedChild['name'] ?? 'Unknown',
        age: updatedChild['age'] ?? 0,
        gender: updatedChild['gender'] ?? 'Not Specified',
        parentName: updatedChild['parentName'] ?? 'Unknown',
        parentContact: updatedChild['parentContact'] ?? 'N/A',
        dateOfBirth: updatedChild['dateOfBirth'],
      );

      if (result.isNotEmpty) {
        // Update local state with the result from the backend
        await updateChildById(childId, result);
        debugPrint('Child updated successfully: $result');
      } else {
        debugPrint('Update returned empty result');
      }
    } catch (e) {
      debugPrint('Error updating child: $e');
      rethrow;
    }
  }

  Future<void> addChild(
    Map<String, dynamic> child, {
    String? role,
    String? userId,
  }) async {
    if (_isCreatingChild) return;
    _isCreatingChild = true;

    try {
      print('\u{1F476} Creating child...');

      final service = ChildService();
      final created = await service.createChild(
        name: child['name'] ?? 'Unknown',
        email: child['email'] ?? '',
        password: child['password'] ?? '',
        age: child['age'] ?? 0,
        gender: child['gender'] ?? 'Not Specified',
        parentName: child['parentName'] ?? 'Unknown',
        parentContact: child['parentContact'] ?? 'N/A',
        condition: child['condition'],
        dateOfBirth: child['dateOfBirth'],
        role: role,
      );

      if (created.isEmpty) {
        throw Exception('Child creation returned empty response');
      }

      final roleStr = role?.toLowerCase() ?? '';
      if (roleStr.contains('therapist')) {
        print('\u{1F504} Refreshing therapist children...');
        await loadChildrenByRole(role: 'therapist', userId: userId);
      } else {
        _children.add(created);
      }

      print('\u{2705} Children count: ${_children.length}');
      notifyListeners();
    } catch (e) {
      debugPrint('\u{274C} Error creating child: $e');
      rethrow;
    } finally {
      _isCreatingChild = false;
    }
  }

  Future<void> addTherapist(Map<String, dynamic> therapist) async {
    try {
      _therapists.add(therapist);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding therapist: $e');
    }
  }

  Future<void> updateTherapistById(String therapistId, Map<String, dynamic> updatedTherapist) async {
    try {
      final therapistIndex = _therapists.indexWhere((t) => t['id'] == therapistId);
      if (therapistIndex != -1) {
        _therapists[therapistIndex] = updatedTherapist;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating therapist by ID: $e');
    }
  }

  Future<void> loadMissedAndActivitiesLists(String therapistId) async {
    try {
      // Fetch children and activities
      final children = await ChildService().fetchChildrenByTherapist();
      final activities = await TherapistService().fetchActivitiesByTherapist(therapistId);

      // Update state
      _children = List<Map<String, dynamic>>.from(children.map((e) => Map<String, dynamic>.from(e)));
      _activities = List<Map<String, dynamic>>.from(activities.map((e) => Map<String, dynamic>.from(e)));

      // Build missed activities list
      _missedActivities = _children.expand((child) {
        final assignments = child['activityAssignments'] as List<dynamic>? ?? [];
        return assignments
            .where((assignment) =>
                normalizeActivityStatus(
                  (assignment['completionStatus'] ?? assignment['status'])?.toString(),
                ) !=
                ActivityStatus.completed)
            .map((assignment) => {
              'childName': child['name'],
              'activityName': assignment['activityName'],
            });
      }).toList();

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading lists: $e');
    }
  }

  Future<void> updateChildDetails({
    required String childId,
    required String name,
    required int age,
    required String gender,
    required String grade,
    required String parentName,
    required String parentContact,
    String? dateOfBirth,
  }) async {
    try {
      debugPrint('Updating child details for ID: $childId');
      final service = ChildService();
      final updatedChild = await service.updateChild(
        childId: childId,
        name: name,
        age: age,
        gender: gender,
        parentName: parentName,
        parentContact: parentContact,
        dateOfBirth: dateOfBirth,
      );

      // Update the local state with the updated child details
      final index = _children.indexWhere((child) => child['id'] == childId);
      if (index != -1) {
        _children[index] = updatedChild;
        debugPrint('Child details updated in state: ${_children[index]}');
        notifyListeners();
      } else {
        debugPrint('Child with ID: $childId not found in state.');
      }
    } catch (e) {
      debugPrint('Error updating child details: $e');
    }
  }

  // Load activities assigned to a specific therapist
  Future<void> loadActivitiesByTherapist(String therapistId) async {
    try {
      debugPrint('loadActivitiesByTherapist called with therapistId: $therapistId');
      _isLoading = true;
      notifyListeners();

      final service = TherapistService();
      final activities = await service.fetchActivitiesByTherapist(therapistId);
      debugPrint('Activities fetched: $activities');

      _activities = List<Map<String, dynamic>>.from(
        activities.map((e) => Map<String, dynamic>.from(e)),
      );

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading activities by therapist: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadActivitiesFromServer({String? role}) async {
    try {
      final service = ActivityService();
      final fetched = await service.fetchActivities(role: role);
      _activities = List<Map<String, dynamic>>.from(
        fetched
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e)),
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading activities from server: $e');
    }
  }

  Future<void> createChild(
    Map<String, dynamic> childData, {
    String? role,
    String? userId,
  }) async {
    try {
      // Validate input data and provide default values or skip null fields
      final service = ChildService();
      final createdChild = await service.createChild(
        name: childData['name'] ?? 'Unknown',
        email: childData['email'] ?? '',
        password: childData['password'] ?? '',
        age: childData['age'] ?? 0,
        gender: childData['gender'] ?? 'Not Specified',
        parentName: childData['parentName'] ?? 'Unknown',
        parentContact: childData['parentContact'] ?? 'N/A',
        condition: childData['condition'],
        dateOfBirth: childData['dateOfBirth'] ?? '',
        role: role,
      );
      if (createdChild.isNotEmpty) {
        final roleStr = role?.toLowerCase() ?? '';
        if (roleStr.contains('therapist')) {
          await loadChildrenByRole(role: 'therapist', userId: userId);
        } else {
          _children.add(createdChild);
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error creating child: $e');
    }
  }
}

