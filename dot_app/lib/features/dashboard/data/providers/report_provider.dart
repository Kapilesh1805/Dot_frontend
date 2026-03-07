import 'package:flutter/foundation.dart';
import 'package:dot_app/features/dashboard/data/models/report_models.dart';
import 'package:dot_app/features/dashboard/data/services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _reportService = ReportService();

  final List<ChildReportSummary> _reports = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  int _page = 1;
  int _limit = 10;
  int _total = 0;
  String _currentRole = '';

  bool _isDetailLoading = false;
  String? _detailErrorMessage;
  ChildReportDetail? _selectedChildDetail;
  Map<String, dynamic>? _selfChildReport;

  List<ChildReportSummary> get reports => List.unmodifiable(_reports);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  int get page => _page;
  int get limit => _limit;
  int get total => _total;
  bool get hasMore => _reports.length < _total;

  bool get isDetailLoading => _isDetailLoading;
  String? get detailErrorMessage => _detailErrorMessage;
  ChildReportDetail? get selectedChildDetail => _selectedChildDetail;
  Map<String, dynamic>? get selfChildReport => _selfChildReport;

  Future<void> loadInitial({required String role, int limit = 10}) async {
    _currentRole = role.trim().toLowerCase();
    _page = 1;
    _limit = limit;
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    try {
      final firstPage = await _reportService.fetchChildReports(
        role: _currentRole,
        page: _page,
        limit: _limit,
      );
      _reports
        ..clear()
        ..addAll(firstPage);
      _total = _reportService.lastTotal;
      _page = _reportService.lastPage;
      _limit = _reportService.lastLimit;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !hasMore || _currentRole.isEmpty) return;

    _isLoadingMore = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nextPage = _page + 1;
      final nextReports = await _reportService.fetchChildReports(
        role: _currentRole,
        page: nextPage,
        limit: _limit,
      );
      _reports.addAll(nextReports);
      _total = _reportService.lastTotal;
      _page = _reportService.lastPage;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    if (_currentRole.isEmpty) return;
    await loadInitial(role: _currentRole, limit: _limit);
  }

  Future<void> loadChildDetail({
    required String role,
    required String childId,
  }) async {
    _isDetailLoading = true;
    _detailErrorMessage = null;
    _selectedChildDetail = null;
    _selfChildReport = null;
    notifyListeners();

    try {
      final detail = await _reportService.fetchChildReportDetail(
        role: role,
        childId: childId,
      );
      _selectedChildDetail = detail;
    } catch (e) {
      _detailErrorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> loadSelfChildReport() async {
    _isDetailLoading = true;
    _detailErrorMessage = null;
    _selectedChildDetail = null;
    _selfChildReport = null;
    notifyListeners();

    try {
      final detail = await _reportService.fetchSelfChildReport();
      _selfChildReport = detail;
      return detail;
    } catch (e) {
      _detailErrorMessage = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }
}
