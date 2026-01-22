import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/models.dart';
import '../models/supabase_client.dart';

/// Provider for managing goals and tactics with database persistence
class GoalProvider with ChangeNotifier {
  List<Goal> _goals = [];
  bool _isLoading = false;
  int _currentWeekNumber = 4; // Default, will be calculated

  List<Goal> get goals => _goals;
  bool get isLoading => _isLoading;
  int get currentWeekNumber => _currentWeekNumber;

  /// Calculate current week number (1-12) based on start date
  /// For MVP, uses a fixed start date; can be customized per user
  void _calculateCurrentWeek() {
    // Using a fixed 12-week period starting from a reference date
    // In production, this could be user-configurable
    final startDate = DateTime(2025, 1, 1); // Q1 2025 start
    final now = DateTime.now();
    final daysSinceStart = now.difference(startDate).inDays;
    final weeksSinceStart = daysSinceStart ~/ 7;

    // Calculate which week of the 12-week cycle we're in
    int week = (weeksSinceStart % 12) + 1;
    if (week < 1) week = 1;
    if (week > 12) week = 12;

    _currentWeekNumber = week;
  }

  /// Current week's execution score (0-100)
  double get currentWeekScore {
    if (_goals.isEmpty) return 0;

    int totalTactics = 0;
    int completedTactics = 0;

    for (final goal in _goals) {
      for (final tactic in goal.tactics) {
        totalTactics++;
        if (tactic.isCompleted) completedTactics++;
      }
    }

    return WeeklyScore.calculateScore(completedTactics, totalTactics);
  }

  /// Get list of failed (incomplete) tactics
  List<Tactic> get failedTactics {
    final failed = <Tactic>[];
    for (final goal in _goals) {
      for (final tactic in goal.tactics) {
        if (!tactic.isCompleted) {
          failed.add(tactic);
        }
      }
    }
    return failed;
  }

  /// Initialize - call this after authentication
  Future<void> initialize() async {
    _calculateCurrentWeek();
    await loadGoalsFromDatabase();
  }

  /// Load goals from database
  Future<void> loadGoalsFromDatabase() async {
    if (!DatabaseHelper.isAuthenticated) return;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await DatabaseHelper.fetchCurrentWeekGoals();
      _goals = response.map((json) => Goal.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      if (kDebugMode) print('Error loading goals: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new goal with tactics and save to database
  Future<void> addGoal(String title, String description, List<String> tacticTitles) async {
    if (!DatabaseHelper.isAuthenticated) return;

    final userId = DatabaseHelper.currentUserId;
    final goalId = const Uuid().v4();
    final now = DateTime.now();

    // Create goal
    final goal = Goal(
      id: goalId,
      userId: userId,
      title: title,
      description: description,
      weekNumber: _currentWeekNumber,
      createdAt: now,
      tactics: [],
    );

    // Add tactics
    for (final tacticTitle in tacticTitles) {
      goal.tactics.add(Tactic(
        id: const Uuid().v4(),
        title: tacticTitle,
        dueDayOfWeek: null, // Can be set by user later
      ));
    }

    // Save to database
    try {
      await Supabase.instance.client.from(Tables.goals).insert({
        'id': goalId,
        'user_id': userId,
        'title': title,
        'description': description,
        'week_number': _currentWeekNumber,
        'created_at': now.toIso8601String(),
      });

      // Save tactics
      for (final tactic in goal.tactics) {
        await Supabase.instance.client.from(Tables.tactics).insert({
          'id': tactic.id,
          'goal_id': goalId,
          'title': tactic.title,
          'is_completed': false,
          'due_day_of_week': tactic.dueDayOfWeek,
        });
      }

      _goals.add(goal);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error saving goal: $e');
      rethrow;
    }
  }

  /// Toggle tactic completion status
  Future<void> toggleTactic(String goalId, String tacticId) async {
    for (final goal in _goals) {
      if (goal.id == goalId) {
        for (final tactic in goal.tactics) {
          if (tactic.id == tacticId) {
            tactic.isCompleted = !tactic.isCompleted;

            // Update in database
            try {
              await DatabaseHelper.updateTacticStatus(tacticId, tactic.isCompleted);
            } catch (e) {
              if (kDebugMode) print('Error updating tactic: $e');
            }

            notifyListeners();
            return;
          }
        }
      }
    }
  }

  /// Add a tactic to a goal
  Future<void> addTactic(String goalId, String title, {int? dueDayOfWeek}) async {
    if (!DatabaseHelper.isAuthenticated) return;

    for (final goal in _goals) {
      if (goal.id == goalId) {
        final tacticId = const Uuid().v4();
        final tactic = Tactic(
          id: tacticId,
          title: title,
          dueDayOfWeek: dueDayOfWeek,
        );

        // Save to database
        try {
          await Supabase.instance.client.from(Tables.tactics).insert({
            'id': tacticId,
            'goal_id': goalId,
            'title': title,
            'is_completed': false,
            'due_day_of_week': dueDayOfWeek,
          });

          goal.tactics.add(tactic);
          notifyListeners();
        } catch (e) {
          if (kDebugMode) print('Error saving tactic: $e');
          rethrow;
        }

        return;
      }
    }
  }

  /// Initialize with demo data (for development/testing)
  void initDemoData() {
    _goals = [
      Goal(
        id: const Uuid().v4(),
        userId: 'demo_user',
        title: 'Launch MVP Version',
        description: 'Ship the first version of 12 Week Year OS',
        weekNumber: _currentWeekNumber,
        createdAt: DateTime.now(),
        tactics: [
          Tactic(id: const Uuid().v4(), title: 'Finalize PRD', dueDayOfWeek: 1),
          Tactic(id: const Uuid().v4(), title: 'Setup Repo', isCompleted: true, dueDayOfWeek: 2),
          Tactic(id: const Uuid().v4(), title: 'API Integration', dueDayOfWeek: 3),
          Tactic(id: const Uuid().v4(), title: 'UI Polish', dueDayOfWeek: 4),
        ],
      ),
      Goal(
        id: const Uuid().v4(),
        userId: 'demo_user',
        title: 'Acquire 10 Beta Users',
        description: 'Get real users to test the product',
        weekNumber: _currentWeekNumber,
        createdAt: DateTime.now(),
        tactics: [
          Tactic(id: const Uuid().v4(), title: '5 Cold Calls', dueDayOfWeek: 2),
          Tactic(id: const Uuid().v4(), title: 'Write Blog Post', dueDayOfWeek: 3),
          Tactic(id: const Uuid().v4(), title: 'Post on Twitter/X', dueDayOfWeek: 4),
        ],
      ),
    ];
    notifyListeners();
  }
}
