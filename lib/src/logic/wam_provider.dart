import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/models.dart';
import '../models/supabase_client.dart';

/// Provider for managing WAM (Weekly Accountability Meeting) sessions
class WamProvider with ChangeNotifier {
  WamSession? _currentSession;
  List<WamMessage> _messages = [];
  bool _isInSession = false;
  bool _isLoading = false;

  WamSession? get currentSession => _currentSession;
  List<WamMessage> get messages => _messages;
  bool get isInSession => _isInSession;
  bool get isLoading => _isLoading;

  /// Check if WAM is required (not completed for current week)
  bool get isWamRequired {
    // In real implementation, check against database
    // For demo, always return true if no completed session
    return !_isInSession;
  }

  /// Check if WAM has been completed for a specific week
  Future<bool> checkWamCompleted(int weekNumber) async {
    if (!DatabaseHelper.isAuthenticated) return false;

    try {
      return await DatabaseHelper.checkWamStatus(weekNumber);
    } catch (e) {
      if (kDebugMode) print('Error checking WAM status: $e');
      return false;
    }
  }

  /// Start a new WAM session
  Future<void> startSession(int weekNumber, double score, List<Tactic> failedTactics) async {
    _isLoading = true;
    notifyListeners();

    final userId = DatabaseHelper.currentUserId;

    // Create session in database
    String? sessionId;
    try {
      final sessionData = await DatabaseHelper.createWamSession(weekNumber);
      sessionId = sessionData[0]['id'] as String?;
    } catch (e) {
      if (kDebugMode) print('Error creating WAM session: $e');
    }

    _currentSession = WamSession(
      id: sessionId ?? const Uuid().v4(),
      userId: userId,
      weekNumber: weekNumber,
      weeklyScore: WeeklyScore(
        id: const Uuid().v4(),
        userId: userId,
        weekNumber: weekNumber,
        year: DateTime.now().year,
        score: score,
        completedTactics: 0,
        totalTactics: failedTactics.length,
        createdAt: DateTime.now(),
      ),
      messages: [],
      status: WamSessionStatus.inProgress,
      startedAt: DateTime.now(),
    );

    _messages = [];
    _isInSession = true;
    _isLoading = false;
    notifyListeners();
  }

  /// Add a message to the session and save to database
  Future<void> addMessage(String content, bool isFromUser) async {
    final message = WamMessage(
      id: const Uuid().v4(),
      content: content,
      isFromUser: isFromUser,
      timestamp: DateTime.now(),
    );

    _messages.add(message);
    notifyListeners();

    // Save to database
    if (_currentSession?.id != null) {
      try {
        await DatabaseHelper.saveWamMessage(
          _currentSession!.id,
          content,
          isFromUser,
        );
      } catch (e) {
        if (kDebugMode) print('Error saving WAM message: $e');
      }
    }
  }

  /// End the WAM session
  Future<void> endSession() async {
    if (_currentSession != null) {
      // Update in database
      try {
        await DatabaseHelper.completeWam(_currentSession!.id);
      } catch (e) {
        if (kDebugMode) print('Error completing WAM session: $e');
      }

      _currentSession = _currentSession!.copyWith(
        status: WamSessionStatus.completed,
      );
    }
    _isInSession = false;
    notifyListeners();
  }

  /// Reset session (for abandoned sessions)
  void resetSession() {
    _currentSession = null;
    _messages = [];
    _isInSession = false;
    notifyListeners();
  }
}

extension on WamSession {
  WamSession copyWith({WamSessionStatus? status}) {
    return WamSession(
      id: id,
      userId: userId,
      weekNumber: weekNumber,
      weeklyScore: weeklyScore,
      messages: messages,
      status: status ?? this.status,
      startedAt: startedAt,
    );
  }
}
