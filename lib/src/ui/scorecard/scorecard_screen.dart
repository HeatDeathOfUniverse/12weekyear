import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../logic/providers.dart';
import '../../models/models.dart';
import 'components/score_indicator.dart';
import 'components/goal_card.dart';
import '../wam/wam_screen.dart';

/// Main Scorecard Screen - The "Face the Facts" interface
class ScorecardScreen extends StatefulWidget {
  const ScorecardScreen({super.key});

  @override
  State<ScorecardScreen> createState() => _ScorecardScreenState();
}

class _ScorecardScreenState extends State<ScorecardScreen> {
  @override
  void initState() {
    super.initState();
    // Data will be loaded by AppRouter after authentication
  }

  @override
  Widget build(BuildContext context) {
    final goalProvider = context.watch<GoalProvider>();
    final score = goalProvider.currentWeekScore;
    final status = _getScoreStatus(score);
    final isCritical = status == ScoreStatus.critical;

    return Scaffold(
      backgroundColor: _getBackgroundColor(status),
      body: SafeArea(
        child: Column(
          children: [
            // Header with week indicator
            _buildHeader(score, status, goalProvider.currentWeekNumber),

            // Main content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Score indicator
                    ScoreIndicator(score: score, status: status),

                    const SizedBox(height: 24),

                    // Goals and tactics
                    if (goalProvider.goals.isEmpty)
                      _buildEmptyState()
                    else
                      ...goalProvider.goals.map((goal) => GoalCard(goal: goal)),

                    const SizedBox(height: 24),

                    // WAM CTA if needed
                    _buildWamCta(isCritical),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(double score, ScoreStatus status, int weekNumber) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(
            color: _getStatusColor(status).withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '12 WEEK YEAR',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: Colors.white70,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getStatusColor(status).withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Week $weekNumber of 12',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _getStatusColor(status),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Icon(
            Icons.flag_outlined,
            size: 64,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No goals set yet',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Set your 12-week goals to start tracking',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWamCta(bool isCritical) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isCritical ? Icons.warning_amber : Icons.chat_bubble_outline,
                color: isCritical ? const Color(0xFFFF6B6B) : Colors.white70,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isCritical ? 'WAM Required - Face the Facts' : 'Weekly Review Available',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isCritical
                ? 'Your score is below 85%. You must complete the Weekly Accountability Meeting before continuing.'
                : 'Ready for your weekly check-in?',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WamScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _getStatusColor(isCritical ? ScoreStatus.critical : ScoreStatus.excellent),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                isCritical ? 'Start Weekly Review (Required)' : 'Start Weekly Review',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getBackgroundColor(ScoreStatus status) {
    switch (status) {
      case ScoreStatus.excellent:
        return const Color(0xFF0D1A0D);
      case ScoreStatus.warning:
        return const Color(0xFF1A1A0D);
      case ScoreStatus.critical:
        return const Color(0xFF1A0D0D);
    }
  }

  Color _getStatusColor(ScoreStatus status) {
    switch (status) {
      case ScoreStatus.excellent:
        return const Color(0xFF4ADE80);
      case ScoreStatus.warning:
        return const Color(0xFFFACC15);
      case ScoreStatus.critical:
        return const Color(0xFFFF6B6B);
    }
  }

  ScoreStatus _getScoreStatus(double score) {
    if (score >= 85) return ScoreStatus.excellent;
    if (score >= 70) return ScoreStatus.warning;
    return ScoreStatus.critical;
  }
}
