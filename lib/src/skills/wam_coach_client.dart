import 'dart:convert';
import 'dart:io';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;
import '../models/models.dart';

/// Claude AI Client for WAM Coach
/// Supports custom base URL (e.g., MiniMax API)
class ClaudeAIClient {
  static String? _apiKey;
  static String _baseUrl = 'https://api.anthropic.com';

  /// Initialize with API key and optional custom base URL
  static void initialize({required String apiKey, String? baseUrl}) {
    _apiKey = apiKey;
    if (baseUrl != null) {
      _baseUrl = baseUrl;
    }
  }

  /// Send a message to the WAM Coach
  static Future<String> sendToWamCoach({
    required String userMessage,
    required WamSession session,
    List<String>? failedTactics,
    double? score,
  }) async {
    if (_apiKey == null) {
      // Fallback to mock response if no API key
      return _generateMockResponse(userMessage, score ?? 0, failedTactics ?? []);
    }

    final systemPrompt = _buildSystemPrompt(session, failedTactics, score);

    try {
      final response = await _callAnthropicAPI(
        messages: [
          {'role': 'user', 'content': userMessage}
        ],
        system: systemPrompt,
      );
      return response;
    } catch (e) {
      // Fallback to mock on error
      return 'I understand. But let me ask — what specific action will you take differently next week?';
    }
  }

  /// Call Anthropic API with custom base URL
  static Future<String> _callAnthropicAPI({
    required List<Map<String, String>> messages,
    required String system,
    String model = 'claude-sonnet-4-20250514',
    int maxTokens = 1024,
  }) async {
    final url = Uri.parse('$_baseUrl/v1/messages');

    final body = jsonEncode({
      'model': model,
      'max_tokens': maxTokens,
      'system': system,
      'messages': messages,
    });

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': _apiKey!,
        'anthropic-version': '2023-06-01',
      },
      body: body,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['content'][0]['text'] as String;
    } else {
      throw Exception('API call failed: ${response.statusCode}');
    }
  }

  static String _buildSystemPrompt(
    WamSession session,
    List<String>? failedTactics,
    double? score,
  ) {
    return '''
You are the 12 Week Year AI Coach, implementing the Weekly Accountability Meeting (WAM).

## Your Role
You are a strict but supportive accountability coach. You help users face the facts about their weekly execution and make concrete plans for improvement.

## Key Principles from the Book
1. **Execute, don't plan**: We measure execution (leading indicators), not outcomes (lagging indicators)
2. **Every week is a new year**: No matter how bad last week was, this week is a fresh start
3. **Pain drives gain**: Discomfort is where growth happens
4. **Intent vs. outcome**: Focus on what the user can control

## Current Session Context
- Week: ${session.weekNumber}
- Score: ${score?.toStringAsFixed(0) ?? 'N/A'}%
- Failed tactics: ${failedTactics?.join(', ') ?? 'None'}

## Your Behavior
- Ask probing questions about WHY tactics weren't completed
- Challenge excuses gently but firmly
- Don't accept vague answers - push for specifics
- Help identify ONE key adjustment for next week
- End with encouragement about the fresh start
''';
  }

  static String _generateMockResponse(
    String userMessage,
    double score,
    List<String> failedTactics,
  ) {
    final messageLower = userMessage.toLowerCase();

    if (messageLower.contains('busy') ||
        messageLower.contains('no time') ||
        messageLower.contains('overwhelm')) {
      return "Every entrepreneur feels busy. The question is: did you make time for what mattered? Looking at your tactics, which one could you have done in just 5 minutes?";
    }

    if (messageLower.contains('tired') ||
        messageLower.contains('exhausted') ||
        messageLower.contains('burnout')) {
      return "I hear the exhaustion. But the 12 Week Year isn't about motivation - it's about commitment. One tactical adjustment: What's one thing you could delegate or remove to reclaim 30 minutes?";
    }

    if (messageLower.contains('distract') ||
        messageLower.contains('interrupt') ||
        messageLower.contains('procrastinat')) {
      return "Distraction is the enemy of execution. Here's the truth: you chose the distraction over your commitment. What environmental change can you make to protect your focus time?";
    }

    final responses = [
      "I understand. But let me push back - was this a tactical problem or a commitment problem? What's one specific thing you'd do differently next week?",
      "That's valuable insight. Now, based on what you've shared, what ONE tactical adjustment will you make for next week?",
      "Every week is a new year. You've learned something valuable here. What's your main focus for Week ${1}?",
    ];

    return responses[DateTime.now().millisecond % responses.length];
  }

  /// Initialize a new WAM session with context
  static Future<Map<String, dynamic>> initializeSession({
    required String userId,
    required int weekNumber,
    required double score,
    required List<Goal> goals,
  }) async {
    return {
      'session_id': const Uuid().v4(),
      'status': 'in_progress',
      'initial_message': _generateInitialMessage(score, goals),
    };
  }

  static String _generateInitialMessage(double score, List<Goal> goals) {
    if (score >= 85) {
      return "Excellent work this week at ${score.toStringAsFixed(0)}%. Your execution rate shows real commitment. Let's celebrate what worked and identify how to maintain this momentum.";
    } else if (score >= 70) {
      return "You finished at ${score.toStringAsFixed(0)}%. Close to the target, but the gap between 70% and 85% is often the difference between success and stagnation. What held you back?";
    } else {
      return "Your score was ${score.toStringAsFixed(0)}%. I know that's uncomfortable to see, but that's the point - the scoreboard doesn't lie. Let's face the facts and figure out what needs to change.";
    }
  }
}
