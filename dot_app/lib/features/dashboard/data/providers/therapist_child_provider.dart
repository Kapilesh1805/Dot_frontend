import 'package:flutter/foundation.dart';

class TherapistChildProvider with ChangeNotifier {
  List<Map<String, dynamic>> _therapists = [];
  List<Map<String, dynamic>> _children = [];
  List<Map<String, dynamic>> _activities = [];

  List<Map<String, dynamic>> get therapists => _therapists;
  List<Map<String, dynamic>> get children => _children;
  List<Map<String, dynamic>> get activities => _activities;

  void addTherapist(Map<String, dynamic> therapist) {
    _therapists.add(therapist);
    notifyListeners();
  }

  void addChild(Map<String, dynamic> child) {
    _children.add(child);
    notifyListeners();
  }

  void updateChild(int index, Map<String, dynamic> child) {
    if (index >= 0 && index < _children.length) {
      _children[index] = child;
      notifyListeners();
    }
  }

  void addActivity(Map<String, dynamic> activity) {
    _activities.add(activity);
    notifyListeners();
  }

  void removeTherapist(int index) {
    if (index >= 0 && index < _therapists.length) {
      _therapists.removeAt(index);
      notifyListeners();
    }
  }

  void removeChild(int index) {
    if (index >= 0 && index < _children.length) {
      _children.removeAt(index);
      notifyListeners();
    }
  }

  void removeActivity(int index) {
    if (index >= 0 && index < _activities.length) {
      _activities.removeAt(index);
      notifyListeners();
    }
  }

  void clearTherapists() {
    _therapists.clear();
    notifyListeners();
  }

  void clearChildren() {
    _children.clear();
    notifyListeners();
  }

  void clearActivities() {
    _activities.clear();
    notifyListeners();
  }
}
