import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../logic/providers.dart';
import '../../../models/models.dart';

/// Goal card component showing goal and its tactics
class GoalCard extends StatelessWidget {
  final Goal goal;

  const GoalCard({super.key, required this.goal});

  @override
  Widget build(BuildContext context) {
    final completedCount = goal.tactics.where((t) => t.isCompleted).length;
    final progress = goal.tactics.isEmpty ? 0 : completedCount / goal.tactics.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Goal header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        goal.title,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$completedCount/${goal.tactics.length}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
                if (goal.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    goal.description,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Tactics list
          ...goal.tactics.map((tactic) => _TacticItem(
                goalId: goal.id,
                tactic: tactic,
              )),
        ],
      ),
    );
  }
}

/// Individual tactic item with checkbox
class _TacticItem extends StatefulWidget {
  final String goalId;
  final Tactic tactic;

  const _TacticItem({required this.goalId, required this.tactic});

  @override
  State<_TacticItem> createState() => _TacticItemState();
}

class _TacticItemState extends State<_TacticItem> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _isLoading ? null : _toggleTactic,
      child: AbsorbPointer(
        absorbing: _isLoading,
        child: Opacity(
          opacity: _isLoading ? 0.6 : 1.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            child: Row(
              children: [
                // Custom checkbox
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: widget.tactic.isCompleted
                        ? const Color(0xFF4ADE80)
                        : Colors.transparent,
                    border: Border.all(
                      color: widget.tactic.isCompleted
                          ? const Color(0xFF4ADE80)
                          : Colors.white30,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: widget.tactic.isCompleted
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.black,
                        )
                      : null,
                ),

                const SizedBox(width: 12),

                // Tactic title
                Expanded(
                  child: Text(
                    widget.tactic.title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: widget.tactic.isCompleted
                          ? Colors.white38
                          : Colors.white.withOpacity(0.9),
                      decoration: widget.tactic.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),

                // Due day indicator
                if (widget.tactic.dueDayOfWeek != null)
                  _DueDayBadge(dayOfWeek: widget.tactic.dueDayOfWeek!),

                // Loading indicator
                if (_isLoading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleTactic() async {
    setState(() => _isLoading = true);

    try {
      await context.read<GoalProvider>().toggleTactic(
        widget.goalId,
        widget.tactic.id,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating tactic: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}

/// Badge showing due day of week
class _DueDayBadge extends StatelessWidget {
  final int dayOfWeek;

  const _DueDayBadge({required this.dayOfWeek});

  static const _dayNames = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday;
    final isPast = dayOfWeek < today;
    final isToday = dayOfWeek == today;

    Color badgeColor;
    if (isToday) {
      badgeColor = const Color(0xFFFF6B6B);
    } else if (isPast) {
      badgeColor = Colors.white.withOpacity(0.2);
    } else {
      badgeColor = Colors.white.withOpacity(0.1);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _dayNames[dayOfWeek] ?? '',
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: isToday || isPast ? Colors.white : Colors.white60,
        ),
      ),
    );
  }
}
