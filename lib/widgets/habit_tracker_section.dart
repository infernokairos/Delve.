import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/vocab_models.dart';
import '../providers/vocab_providers.dart';
import '../themes/app_themes.dart';
import 'habit_calendar_dialog.dart';

/// Read-only Deck Completion Habit Tracker inspired by task-planner:
/// Records days when a deck review is achieved; tapping opens the full monthly calendar.
class HabitTrackerSection extends ConsumerWidget {
  const HabitTrackerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final state = ref.watch(delveProvider);
    final achievedDates = state.achievedDates;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final doneToday = achievedDates.contains(ActiveStudySession.dateKey(today));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showHabitCalendarDialog(context),
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: colorScheme.toneSecondary(0.24),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    doneToday
                        ? Icons.verified_rounded
                        : Icons.local_fire_department_rounded,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Deck Habit',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${state.streakDays}d streak • ${achievedDates.length} achieved',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: List.generate(7, (idx) {
                  final d = monday.add(Duration(days: idx));
                  final k = ActiveStudySession.dateKey(d);
                  final done = achievedDates.contains(k);
                  final isToday = idx == today.weekday - 1;
                  final isFuture = d.isAfter(today);

                  return Expanded(
                    child: Container(
                      height: 32,
                      margin: EdgeInsets.only(right: idx < 6 ? 6 : 0),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: done
                            ? colorScheme.primary
                            : colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(10),
                        border: isToday && !done
                            ? Border.all(
                                color: colorScheme.primary,
                                width: 1.3,
                              )
                            : null,
                      ),
                      child: Text(
                        dayLetters[idx],
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: done
                              ? colorScheme.onPrimary
                              : (isFuture
                                  ? colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.4)
                                  : colorScheme.onSurfaceVariant),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
