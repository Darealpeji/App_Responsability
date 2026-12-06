import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/week_utils.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../settings/settings_screen.dart';
import '../widgets/star_burst.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final GlobalKey<StarBurstState> _starKey = GlobalKey<StarBurstState>();

  Future<void> _toggleTask(Week week, WeekTask task) async {
    final repo = ref.read(weeksRepositoryProvider);
    final updated = await repo.setTask(week.weekStart, task.index, !task.done);
    if (!task.done) {
      _starKey.currentState?.burst(big: updated.doneCount == 7);
    }
    ref.invalidate(weekProvider(week.weekStart));
    ref.invalidate(statsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(statsProvider);
    final weekStart = ref.watch(selectedWeekProvider);
    final week = ref.watch(weekProvider(weekStart));
    final today = weekKeyOf(DateTime.now());
    final isCurrent = weekStart == today;
    final todayIndex = DateTime.now().weekday - 1;

    return Scaffold(
      appBar: AppBar(
        title: stats.when(
          data: (s) => Text('Salut ${s.kidName} !'),
          loading: () => const Text('Missions du champion'),
          error: (_, __) => const Text('Missions du champion'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(statsProvider);
              ref.invalidate(weekProvider(weekStart));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                stats.when(
                  data: (s) => _QuestCard(stats: s),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 16),
                _WeekNav(weekStart: weekStart, isCurrent: isCurrent),
                const SizedBox(height: 12),
                week.when(
                  data: (w) => _WeekView(week: w, isCurrent: isCurrent, todayIndex: todayIndex, onToggle: (t) => _toggleTask(w, t)),
                  loading: () => const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator())),
                  error: (e, _) => Center(child: Text('Erreur: $e')),
                ),
              ],
            ),
          ),
          StarBurst(key: _starKey),
        ],
      ),
    );
  }
}

class _QuestCard extends StatelessWidget {
  final Stats stats;

  const _QuestCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final unlocked = stats.switchUnlocked;
    final pct = (stats.perfectWeeks / stats.switchGoalWeeks).clamp(0.0, 1.0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(unlocked ? '🎮' : '🔒', style: const TextStyle(fontSize: 26)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    unlocked ? 'Switch débloquée !' : 'Quête : la Switch',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text('${stats.totalEuros} €', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: starYellow)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              unlocked
                  ? 'Niveau terminé, bravo champion !'
                  : '${stats.perfectWeeks}/${stats.switchGoalWeeks} semaines parfaites — encore ${stats.switchGoalWeeks - stats.perfectWeeks} !',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 14,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(unlocked ? successGreen : switchRed),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('Cette semaine : ${stats.currentDoneCount}/7', style: Theme.of(context).textTheme.bodyMedium),
                const Spacer(),
                if (stats.perfectWeeks > 0) Text('🔥 ${stats.perfectWeeks} semaine(s) parfaite(s)', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekNav extends ConsumerWidget {
  final String weekStart;
  final bool isCurrent;

  const _WeekNav({required this.weekStart, required this.isCurrent});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => ref.read(selectedWeekProvider.notifier).state = addDaysToWeek(weekStart, -7),
        ),
        const SizedBox(width: 8),
        Text(weekLabel(weekStart), style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          icon: const Icon(Icons.chevron_right),
          onPressed: isCurrent ? null : () => ref.read(selectedWeekProvider.notifier).state = addDaysToWeek(weekStart, 7),
        ),
      ],
    );
  }
}

class _WeekView extends StatelessWidget {
  final Week week;
  final bool isCurrent;
  final int todayIndex;
  final void Function(WeekTask) onToggle;

  const _WeekView({required this.week, required this.isCurrent, required this.todayIndex, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final pct = week.doneCount / 7;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 10,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(week.doneCount == 7 ? successGreen : switchRed),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            week.doneCount == 7 ? 'Semaine parfaite ! +1 € ⭐' : '${week.doneCount}/7 missions validées',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: week.doneCount == 7 ? successGreen : null),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 700 ? 3 : (constraints.maxWidth > 420 ? 2 : 1);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 150,
              ),
              itemCount: week.tasks.length,
              itemBuilder: (context, i) {
                final t = week.tasks[i];
                final isToday = isCurrent && i == todayIndex;
                return _TaskCard(task: t, isToday: isToday, onToggle: () => onToggle(t));
              },
            );
          },
        ),
      ],
    );
  }
}

class _TaskCard extends StatefulWidget {
  final WeekTask task;
  final bool isToday;
  final VoidCallback onToggle;

  const _TaskCard({required this.task, required this.isToday, required this.onToggle});

  @override
  State<_TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<_TaskCard> with SingleTickerProviderStateMixin {
  late final AnimationController _tap = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  void _onTap() {
    _tap.forward().then((_) => _tap.reverse());
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final done = widget.task.done;
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 0.94).animate(CurvedAnimation(parent: _tap, curve: Curves.easeOut)),
      child: Card(
        color: done ? Theme.of(context).colorScheme.surface.withValues(alpha: 1) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: widget.isToday && !done
              ? const BorderSide(color: switchRed, width: 2.5)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: _onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (widget.isToday)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: switchRed, borderRadius: BorderRadius.circular(999)),
                        child: const Text('MISSION DU JOUR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white)),
                      )
                    else
                      Text(widget.task.day, style: Theme.of(context).textTheme.bodyMedium),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: done
                          ? const CircleAvatar(radius: 14, backgroundColor: successGreen, child: Icon(Icons.check, color: Colors.white, size: 18))
                          : CircleAvatar(radius: 14, backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest, child: const Icon(Icons.star_outline, size: 18)),
                    ),
                  ],
                ),
                const Spacer(),
                Center(child: Text(widget.task.emoji, style: const TextStyle(fontSize: 38))),
                const Spacer(),
                Text(widget.task.task, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
