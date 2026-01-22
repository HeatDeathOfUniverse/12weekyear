import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/models.dart';

/// Score indicator component - The "Face the Facts" tension visualizer
class ScoreIndicator extends StatelessWidget {
  final double score;
  final ScoreStatus status;

  const ScoreIndicator({
    super.key,
    required this.score,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _getGradientColors().first.withOpacity(0.3),
            _getGradientColors().last.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _getColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Score display
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                score.toStringAsFixed(0),
                style: GoogleFonts.inter(
                  fontSize: 72,
                  fontWeight: FontWeight.w800,
                  color: _getColor(),
                  height: 1,
                ),
              ),
              const Text(
                '%',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: Colors.white54,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Status label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: _getColor().withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _getStatusText(),
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _getColor(),
                letterSpacing: 0.5,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Progress bar
          _ProgressBar(score: score, color: _getColor()),

          const SizedBox(height: 12),

          // Target indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Target: 85%',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white54,
                ),
              ),
              Text(
                _getProgressLabel(),
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _getColor(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getStatusText() {
    switch (status) {
      case ScoreStatus.excellent:
        return 'ON TRACK';
      case ScoreStatus.warning:
        return 'AT RISK';
      case ScoreStatus.critical:
        return 'CRITICAL';
    }
  }

  Color _getColor() {
    switch (status) {
      case ScoreStatus.excellent:
        return const Color(0xFF4ADE80);
      case ScoreStatus.warning:
        return const Color(0xFFFACC15);
      case ScoreStatus.critical:
        return const Color(0xFFFF6B6B);
    }
  }

  List<Color> _getGradientColors() {
    switch (status) {
      case ScoreStatus.excellent:
        return [const Color(0xFF4ADE80), const Color(0xFF22C55E)];
      case ScoreStatus.warning:
        return [const Color(0xFFFACC15), const Color(0xFFEAB308)];
      case ScoreStatus.critical:
        return [const Color(0xFFFF6B6B), const Color(0xFFEF4444)];
    }
  }

  String _getProgressLabel() {
    final remaining = 85 - score;
    if (remaining <= 0) return 'Target reached!';
    return '${remaining.toStringAsFixed(0)}% to go';
  }
}

class _ProgressBar extends StatelessWidget {
  final double score;
  final Color color;

  const _ProgressBar({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    final progress = (score / 100).clamp(0, 1);

    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        children: [
          // Background
          SizedBox(
            width: double.infinity,
            height: 8,
          ),
          // Progress
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: MediaQuery.of(context).size.width * 0.7 * progress,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          // Target marker
          Positioned(
            left: MediaQuery.of(context).size.width * 0.7 * 0.85,
            top: -2,
            bottom: -2,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
