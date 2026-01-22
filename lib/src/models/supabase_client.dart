import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase client singleton
final supabase = Supabase.instance.client;

/// Database table names
class Tables {
  static const String users = 'users';
  static const String goals = 'goals';
  static const String tactics = 'tactics';
  static const String weeklyScores = 'weekly_scores';
  static const String wamSessions = 'wam_sessions';
  static const String wamMessages = 'wam_messages';
}

/// Database helper functions
class DatabaseHelper {
  /// Get current user ID
  static String get currentUserId => supabase.auth.currentUser?.id ?? '';

  /// Check if user is authenticated
  static bool get isAuthenticated => supabase.auth.currentUser != null;

  /// Fetch user's current week goals
  static Future<List<dynamic>> fetchCurrentWeekGoals() async {
    final response = await supabase
        .from(Tables.goals)
        .select('*, tactics:tactics(*)')
        .eq('user_id', currentUserId)
        .eq('is_active', true)
        .order('created_at');

    return response;
  }

  /// Update tactic completion status
  static Future<void> updateTacticStatus(String tacticId, bool completed) async {
    await supabase
        .from(Tables.tactics)
        .update({'is_completed': completed})
        .eq('id', tacticId);
  }

  /// Check WAM completion status
  static Future<bool> checkWamStatus(int weekNumber) async {
    final response = await supabase
        .from(Tables.weeklyScores)
        .select('wam_completed')
        .eq('user_id', currentUserId)
        .eq('week_number', weekNumber)
        .maybeSingle();

    return response?['wam_completed'] ?? false;
  }

  /// Create new WAM session
  static Future<dynamic> createWamSession(int weekNumber) async {
    return await supabase.from(Tables.wamSessions).insert({
      'user_id': currentUserId,
      'week_number': weekNumber,
      'status': 'in_progress',
    }).select();
  }

  /// Save WAM message
  static Future<void> saveWamMessage(
      String sessionId, String content, bool isFromUser) async {
    await supabase.from(Tables.wamMessages).insert({
      'session_id': sessionId,
      'content': content,
      'is_from_user': isFromUser,
    });
  }

  /// Mark WAM as completed
  static Future<void> completeWam(String sessionId) async {
    await supabase
        .from(Tables.wamSessions)
        .update({'status': 'completed'}).eq('id', sessionId);

    // Also update weekly score
    final session = await supabase
        .from(Tables.wamSessions)
        .select('week_number')
        .eq('id', sessionId)
        .single();

    await supabase
        .from(Tables.weeklyScores)
        .update({
          'wam_completed': true,
          'wam_completed_at': DateTime.now().toIso8601String(),
        })
        .eq('user_id', currentUserId)
        .eq('week_number', session['week_number']);
  }
}
