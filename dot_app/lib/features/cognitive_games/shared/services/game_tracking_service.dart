import 'dart:convert';

import 'package:dot_app/features/cognitive_games/shared/models/game_session_result.dart';
import 'package:dot_app/features/dashboard/data/services/activity_service.dart';
import 'package:dot_app/shared/services/api_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GameTrackingService {
  static const String _progressPrefix = 'cognitive_game_progress_';
  static const String _pendingTrackingKey = 'cognitive_game_pending_tracking_v1';

  final ApiService _api = ApiService();
  final ActivityService _activityService = ActivityService();

  Future<void> saveProgress(
    String gameKey,
    Map<String, dynamic> progress,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_progressPrefix$gameKey',
      jsonEncode(progress),
    );
  }

  Future<Map<String, dynamic>?> loadProgress(String gameKey) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_progressPrefix$gameKey');
    if (raw == null || raw.trim().isEmpty) return null;

    try {
      final parsed = jsonDecode(raw);
      if (parsed is Map<String, dynamic>) return parsed;
      if (parsed is Map) {
        return Map<String, dynamic>.from(parsed);
      }
    } catch (error) {
      debugPrint('GameTrackingService.loadProgress parse error: $error');
    }
    return null;
  }

  Future<void> clearProgress(String gameKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_progressPrefix$gameKey');
  }

  Future<bool> submitSession(GameSessionResult result) async {
    final payload = result.toTrackingPayload();
    await flushPendingSessions();

    try {
      final response = await _api.post('/games/progress', data: payload);
      if (_isSuccessfulResponse(response)) {
        return true;
      }
    } catch (error) {
      debugPrint('GameTrackingService.submitSession (/games/progress): $error');
    }

    try {
      final success = await _activityService.submitGameScore(
        childId: result.childId,
        gameType: result.activityType,
        score: result.score,
        accuracy: result.accuracyPercent,
        timeSpent: result.timeTakenSeconds,
        attempts: result.attempts,
        correctAnswers: result.correctAnswers,
      );
      if (success) return true;
    } catch (error) {
      debugPrint('GameTrackingService.submitSession fallback failed: $error');
    }

    await _storePending(payload);
    return false;
  }

  Future<void> flushPendingSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_pendingTrackingKey);
    if (raw == null || raw.trim().isEmpty) return;

    List<dynamic> pending;
    try {
      final parsed = jsonDecode(raw);
      if (parsed is! List) return;
      pending = parsed;
    } catch (_) {
      return;
    }

    final remaining = <Map<String, dynamic>>[];
    for (final entry in pending) {
      if (entry is! Map) continue;
      final payload = Map<String, dynamic>.from(entry.cast<String, dynamic>());
      try {
        final response = await _api.post('/games/progress', data: payload);
        if (!_isSuccessfulResponse(response)) {
          remaining.add(payload);
        }
      } catch (_) {
        remaining.add(payload);
      }
    }

    if (remaining.isEmpty) {
      await prefs.remove(_pendingTrackingKey);
    } else {
      await prefs.setString(_pendingTrackingKey, jsonEncode(remaining));
    }
  }

  bool _isSuccessfulResponse(dynamic response) {
    if (response == null) return false;
    if (response is! Map<String, dynamic>) return true;
    if (response.containsKey('success')) return response['success'] == true;
    if (response.containsKey('ok')) return response['ok'] == true;
    if (response.containsKey('status')) {
      final status = response['status']?.toString().toLowerCase() ?? '';
      if (status == 'ok' || status == 'success' || status == 'created') {
        return true;
      }
    }
    if (response.containsKey('error')) return response['error'] == null;
    return true;
  }

  Future<void> _storePending(Map<String, dynamic> payload) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_pendingTrackingKey);
    final queue = <Map<String, dynamic>>[];

    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final parsed = jsonDecode(raw);
        if (parsed is List) {
          for (final item in parsed) {
            if (item is Map) {
              queue.add(Map<String, dynamic>.from(item.cast<String, dynamic>()));
            }
          }
        }
      } catch (_) {
        // keep queue empty if parse fails
      }
    }

    queue.add(payload);
    await prefs.setString(_pendingTrackingKey, jsonEncode(queue));
  }
}
