import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../logic/providers.dart';
import '../../logic/wam_provider.dart';
import '../../models/models.dart';
import '../../skills/wam_coach_client.dart';
import '../scorecard/scorecard_screen.dart';

/// WAM (Weekly Accountability Meeting) Screen - AI Coach Interface
class WamScreen extends StatefulWidget {
  const WamScreen({super.key});

  @override
  State<WamScreen> createState() => _WamScreenState();
}

class _WamScreenState extends State<WamScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startSession();
  }

  void _startSession() {
    final goalProvider = context.read<GoalProvider>();
    final failedTactics = goalProvider.failedTactics;
    final score = goalProvider.currentWeekScore;

    context.read<WamProvider>().startSession(
      4, // Current week
      score,
      failedTactics,
    );

    // Add initial coach message using real AI
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _sendToAI(_getInitialCoachMessage(score, failedTactics.length));
    });
  }

  String _getInitialCoachMessage(double score, int failedCount) {
    if (score >= 85) {
      return "Excellent work this week. You hit ${score.toStringAsFixed(0)}% execution rate. Let's review what worked so we can replicate it next week.";
    } else if (score >= 70) {
      return "You finished at ${score.toStringAsFixed(0)}%. Close to the target, but not quite there. What stopped you from hitting that last 15%?";
    } else {
      return "Your score was ${score.toStringAsFixed(0)}%. You missed $failedCount tactics. I'm not here to judge — I'm here to help you face the facts. Why do you think you fell short this week?";
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wamProvider = context.watch<WamProvider>();
    final goalProvider = context.watch<GoalProvider>();

    return WillPopScope(
      onWillPop: () async {
        if (wamProvider.isInSession && wamProvider.messages.length <= 1) {
          return true;
        }
        _showExitDialog();
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D0D),
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white70),
            onPressed: () => _showExitDialog(),
          ),
          title: Column(
            children: [
              Text(
                'WEEKLY REVIEW',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                'Week 4 • AI Coach',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white54),
              onPressed: () {
                context.read<WamProvider>().resetSession();
                _startSession();
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // Score summary
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.analytics_outlined, color: Colors.white54),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Last Week\'s Score',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.white54,
                          ),
                        ),
                        Text(
                          '${goalProvider.currentWeekScore.toStringAsFixed(0)}%',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: goalProvider.currentWeekScore >= 85
                                ? const Color(0xFF4ADE80)
                                : goalProvider.currentWeekScore >= 70
                                    ? const Color(0xFFFACC15)
                                    : const Color(0xFFFF6B6B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Chat messages
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: wamProvider.messages.length,
                itemBuilder: (context, index) {
                  final message = wamProvider.messages[index];
                  return _ChatBubble(
                    message: message,
                    isFirst: index == 0,
                  );
                },
              ),
            ),

            // Loading indicator
            if (_isLoading)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF4ADE80),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'AI Coach is thinking...',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),

            // Input area
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: Colors.white,
                ),
                decoration: InputDecoration(
                  hintText: 'Your answer...',
                  hintStyle: GoogleFonts.inter(
                    color: Colors.white38,
                  ),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _isLoading ? null : _sendMessage,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF4ADE80),
                      const Color(0xFF22C55E),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _isLoading ? Icons.hourglass_empty : Icons.send,
                  color: Colors.black,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    final wamProvider = context.read<WamProvider>();
    wamProvider.addMessage(text, true);
    _controller.clear();

    _scrollToBottom();

    // Send to real AI
    _sendToAI(text);
  }

  Future<void> _sendToAI(String userMessage) async {
    setState(() => _isLoading = true);

    try {
      final wamProvider = context.read<WamProvider>();
      final goalProvider = context.read<GoalProvider>();

      final response = await ClaudeAIClient.sendToWamCoach(
        userMessage: userMessage,
        session: wamProvider.currentSession!,
        failedTactics: goalProvider.failedTactics.map((t) => t.title).toList(),
        score: goalProvider.currentWeekScore,
      );

      if (mounted) {
        wamProvider.addMessage(response, false);
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        final wamProvider = context.read<WamProvider>();
        wamProvider.addMessage(
          'I understand. Let\'s focus on what you can control. What\'s one specific action you\'ll take next week?',
          false,
        );
        _scrollToBottom();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Exit Weekly Review?',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        content: Text(
          'You must complete the Weekly Accountability Meeting to unlock next week\'s scorecard.',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: Colors.white70,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Continue Review',
              style: GoogleFonts.inter(
                color: const Color(0xFF4ADE80),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const ScorecardScreen(),
                ),
              );
            },
            child: Text(
              'Exit Anyway',
              style: GoogleFonts.inter(
                color: const Color(0xFFFF6B6B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final WamMessage message;
  final bool isFirst;

  const _ChatBubble({required this.message, required this.isFirst});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isFromUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: 12,
          left: isUser ? 48 : 0,
          right: isUser ? 0 : 48,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser
              ? const Color(0xFF4ADE80)
              : Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
        ),
        child: Text(
          message.content,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isUser ? Colors.black : Colors.white,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}
