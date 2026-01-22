/// Represents a 12-week goal
class Goal {
  final String id;
  final String userId;
  final String title;
  final String description;
  final List<Tactic> tactics;
  final int weekNumber; // 1-12
  final DateTime createdAt;

  Goal({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.tactics,
    required this.weekNumber,
    required this.createdAt,
  });

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      tactics: (json['tactics'] as List<dynamic>?)
              ?.map((t) => Tactic.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
      weekNumber: json['week_number'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'tactics': tactics.map((t) => t.toJson()).toList(),
      'week_number': weekNumber,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// Represents a single tactic within a goal
class Tactic {
  String id;
  String title;
  bool isCompleted;
  final int? dueDayOfWeek; // 1=Monday, 7=Sunday

  Tactic({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.dueDayOfWeek,
  });

  factory Tactic.fromJson(Map<String, dynamic> json) {
    return Tactic(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['is_completed'] as bool? ?? false,
      dueDayOfWeek: json['due_day_of_week'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'is_completed': isCompleted,
      'due_day_of_week': dueDayOfWeek,
    };
  }
}

/// Weekly execution score
class WeeklyScore {
  final String id;
  final String userId;
  final int weekNumber;
  final int year;
  final double score; // 0-100
  final int completedTactics;
  final int totalTactics;
  final bool wamCompleted;
  final DateTime? wamCompletedAt;
  final DateTime createdAt;

  WeeklyScore({
    required this.id,
    required this.userId,
    required this.weekNumber,
    required this.year,
    required this.score,
    required this.completedTactics,
    required this.totalTactics,
    this.wamCompleted = false,
    this.wamCompletedAt,
    required this.createdAt,
  });

  /// Calculate score based on tactics
  static double calculateScore(int completed, int total) {
    if (total == 0) return 0;
    return (completed / total) * 100;
  }

  /// Check if score meets the 85% threshold
  bool get isPassing => score >= 85;

  /// Get status level for UI
  ScoreStatus get status {
    if (score >= 85) return ScoreStatus.excellent;
    if (score >= 70) return ScoreStatus.warning;
    return ScoreStatus.critical;
  }

  factory WeeklyScore.fromJson(Map<String, dynamic> json) {
    return WeeklyScore(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      weekNumber: json['week_number'] as int,
      year: json['year'] as int,
      score: (json['score'] as num).toDouble(),
      completedTactics: json['completed_tactics'] as int,
      totalTactics: json['total_tactics'] as int,
      wamCompleted: json['wam_completed'] as bool? ?? false,
      wamCompletedAt: json['wam_completed_at'] != null
          ? DateTime.parse(json['wam_completed_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'week_number': weekNumber,
      'year': year,
      'score': score,
      'completed_tactics': completedTactics,
      'total_tactics': totalTactics,
      'wam_completed': wamCompleted,
      'wam_completed_at': wamCompletedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}

enum ScoreStatus {
  excellent,
  warning,
  critical,
}

/// WAM Session for AI coaching
class WamSession {
  final String id;
  final String userId;
  final int weekNumber;
  final WeeklyScore weeklyScore;
  final List<WamMessage> messages;
  final WamSessionStatus status;
  final DateTime startedAt;

  WamSession({
    required this.id,
    required this.userId,
    required this.weekNumber,
    required this.weeklyScore,
    required this.messages,
    required this.status,
    required this.startedAt,
  });

  factory WamSession.fromJson(Map<String, dynamic> json) {
    return WamSession(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      weekNumber: json['week_number'] as int,
      weeklyScore: WeeklyScore.fromJson(json['weekly_score'] as Map<String, dynamic>),
      messages: (json['messages'] as List<dynamic>?)
              ?.map((m) => WamMessage.fromJson(m as Map<String, dynamic>))
              .toList() ??
          [],
      status: WamSessionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => WamSessionStatus.inProgress,
      ),
      startedAt: DateTime.parse(json['started_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'week_number': weekNumber,
      'weekly_score': weeklyScore.toJson(),
      'messages': messages.map((m) => m.toJson()).toList(),
      'status': status.name,
      'started_at': startedAt.toIso8601String(),
    };
  }
}

class WamMessage {
  final String id;
  final String content;
  final bool isFromUser;
  final DateTime timestamp;

  WamMessage({
    required this.id,
    required this.content,
    required this.isFromUser,
    required this.timestamp,
  });

  factory WamMessage.fromJson(Map<String, dynamic> json) {
    return WamMessage(
      id: json['id'] as String,
      content: json['content'] as String,
      isFromUser: json['is_from_user'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'is_from_user': isFromUser,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

enum WamSessionStatus {
  inProgress,
  completed,
  abandoned,
}
