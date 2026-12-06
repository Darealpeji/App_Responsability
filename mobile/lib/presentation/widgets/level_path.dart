import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';

class LevelPath extends StatelessWidget {
  final Week week;
  final bool isCurrent;
  final int todayIndex;
  final void Function(WeekTask) onToggle;

  const LevelPath({
    super.key,
    required this.week,
    required this.isCurrent,
    required this.todayIndex,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final track = dark ? darkCard : const Color(0xFFE5E5EA);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: shadowCard,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🗺️ Carte de la semaine', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                for (var i = 0; i < week.tasks.length; i++) ...[
                  _LevelNode(
                    task: week.tasks[i],
                    isToday: isCurrent && i == todayIndex,
                    onTap: () => onToggle(week.tasks[i]),
                  ),
                  if (i < week.tasks.length - 1)
                    Container(
                      width: 20,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 22),
                      decoration: BoxDecoration(
                        color: week.tasks[i].done ? adventureRed : track,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelNode extends StatelessWidget {
  final WeekTask task;
  final bool isToday;
  final VoidCallback onTap;

  const _LevelNode({required this.task, required this.isToday, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final done = task.done;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = done ? adventureRed : (isToday ? Colors.white : (dark ? darkCard : const Color(0xFFE5E5EA)));
    final border = isToday && !done ? orange : (done ? adventureRed : Colors.transparent);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border: Border.all(color: border, width: 3),
                  boxShadow: shadowCard,
                ),
                child: Center(
                  child: done
                      ? const Icon(Icons.star, color: Colors.white, size: 26)
                      : Text(task.emoji, style: const TextStyle(fontSize: 22)),
                ),
              ),
              if (done)
                const Positioned(
                  top: -8,
                  right: -6,
                  child: CircleAvatar(radius: 9, backgroundColor: energyYellow, child: Icon(Icons.check, size: 12, color: primaryDark)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            task.day.substring(0, 2),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: isToday ? adventureRed : (dark ? Colors.white70 : gray)),
          ),
        ],
      ),
    );
  }
}
