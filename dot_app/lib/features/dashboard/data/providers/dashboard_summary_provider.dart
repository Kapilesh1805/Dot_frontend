import 'package:flutter/foundation.dart';
import 'package:dot_app/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:dot_app/features/dashboard/data/services/dashboard_service.dart';

class DashboardSummaryProvider extends ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();

  DashboardSummaryModel _summary = const DashboardSummaryModel.empty();
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  DashboardSummaryModel get summary => _summary;
  DashboardSummaryStats get stats => _summary.stats;
  List<DashboardRecentActivity> get recentActivities => _summary.recentActivities;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  Future<void> loadSummary({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !forceRefresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _summary = await _dashboardService.fetchDashboardSummary();
      _hasLoaded = true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadSummary(forceRefresh: true);
  }

  void reset() {
    _summary = const DashboardSummaryModel.empty();
    _isLoading = false;
    _hasLoaded = false;
    _errorMessage = null;
    notifyListeners();
  }
}
