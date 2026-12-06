import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/week_utils.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../settings/settings_screen.dart';
import '../widgets/game_button.dart';
import '../widgets/game_card.dart';
import '../widgets/illustrations.dart';
import '../widgets/star_burst.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final VoidCallback? onOpenSettings;

  const HomeScreen({super.key, this.onOpenSettings});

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
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark ? [darkBg, darkBg2] : [skyColor, Colors.white],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const RaceScene(height: 170),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(statsProvider);
                      ref.invalidate(weekProvider(weekStart));
                    },
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      children: [
                        const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const ArtIcon(Art.sparkle, size: 22, color: energyYellow),
                      const SizedBox(width: 8),
                      Text('Missions du ', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: primaryDark)),
                      Text('champion', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: primaryBlue)),
                      const SizedBox(width: 8),
                      const ArtIcon(Art.star, size: 20, color: energyYellow),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            stats.when(
                              data: (s) => Row(
                                children: [
                                  Flexible(child: Text('Bonjour ${s.kidName} !', style: Theme.of(context).textTheme.displayLarge)),
                                  const SizedBox(width: 8),
                                  const ArtIcon(Art.sparkle, size: 24, color: energyYellow),
                                ],
                              ),
                              loading: () => Text('Missions du champion', style: Theme.of(context).textTheme.displayLarge),
                              error: (_, __) => Text('Missions du champion', style: Theme.of(context).textTheme.displayLarge),
                            ),
                            Text('Prêt pour ta mission du jour ?', style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.settings_outlined),
                        onPressed: () {
                          if (widget.onOpenSettings != null) {
                            widget.onOpenSettings!();
                          } else {
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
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
    return GameCard(
      color: cream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ArtIcon(unlocked ? Art.gamepad : Art.lock, size: 32, color: unlocked ? lilac : gray),
              const SizedBox(width: 12),
              Expanded(
                child: Text(unlocked ? 'Switch débloquée !' : 'Quête : la Switch', style: Theme.of(context).textTheme.titleLarge),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ArtIcon(Art.coin, size: 22, color: energyYellow),
                  const SizedBox(width: 4),
                  Text('${stats.totalEuros} €', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: orange)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const ArtIcon(Art.flag, size: 30, color: adventureRed),
              const SizedBox(width: 10),
              Text(
                unlocked ? 'Objectif atteint !' : '${stats.perfectWeeks} / ${stats.switchGoalWeeks}',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28),
              ),
              const SizedBox(width: 8),
              if (!unlocked)
                Flexible(
                  child: Text(
                    'semaines parfaites — encore ${stats.switchGoalWeeks - stats.perfectWeeks} !',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              if (unlocked) ...[
                const ArtIcon(Art.trophy, size: 26, color: energyYellow),
                const SizedBox(width: 4),
                Flexible(child: Text('bravo champion !', style: Theme.of(context).textTheme.bodyMedium)),
              ],
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 16,
              backgroundColor: Colors.black.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation<Color>(unlocked ? successGreen : energyYellow),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Cette semaine : ${stats.currentDoneCount}/7 ', style: Theme.of(context).textTheme.bodyMedium),
                  const ArtIcon(Art.star, size: 16, color: energyYellow),
                ],
              ),
              const Spacer(),
              if (stats.perfectWeeks > 0)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ArtIcon(Art.flame, size: 18, color: orange),
                    const SizedBox(width: 4),
                    Text('${stats.perfectWeeks} parfaite(s)', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
            ],
          ),
        ],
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
        _NavButton(label: '‹', onTap: () => ref.read(selectedWeekProvider.notifier).state = addDaysToWeek(weekStart, -7)),
        const SizedBox(width: 12),
        Text(weekLabel(weekStart), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(width: 12),
        _NavButton(label: '›', onTap: isCurrent ? null : () => ref.read(selectedWeekProvider.notifier).state = addDaysToWeek(weekStart, 7)),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _NavButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: shadowCard,
        ),
        child: Center(child: Text(label, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: primaryBlue))),
      ),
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
    final todayTask = isCurrent && todayIndex < week.tasks.length ? week.tasks[todayIndex] : null;
    final others = week.tasks.where((t) => t != todayTask).toList();
    return Column(
      children: [
        if (todayTask != null) _TodayCard(task: todayTask, onToggle: () => onToggle(todayTask)),
        if (todayTask != null) const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 132,
          ),
          itemCount: others.length,
          itemBuilder: (context, i) => _DayCard(task: others[i], onToggle: () => onToggle(others[i])),
        ),
        const SizedBox(height: 12),
        week.doneCount == 7
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const ArtIcon(Art.star, size: 20, color: energyYellow),
                  const SizedBox(width: 6),
                  Text('Semaine parfaite ! +1 €', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: successGreen)),
                  const SizedBox(width: 6),
                  const ArtIcon(Art.star, size: 20, color: energyYellow),
                ],
              )
            : Text(
                '${week.doneCount}/7 missions validées',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
      ],
    );
  }
}

class _TodayCard extends StatelessWidget {
  final WeekTask task;
  final VoidCallback onToggle;

  const _TodayCard({required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final done = task.done;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: adventureRed, width: 3),
        boxShadow: shadowCard,
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(20)),
            child: Center(child: ArtIcon(taskArtFor(task.emoji), size: 40)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: adventureRed, borderRadius: BorderRadius.circular(999)),
                  child: const Text('MISSION DU JOUR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.5)),
                ),
                const SizedBox(height: 6),
                Text(task.task, style: Theme.of(context).textTheme.titleMedium),
                Text(task.day, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 120,
            child: GameButton.success(
              label: done ? 'VALIDÉ !' : 'JE VALIDE !',
              onPressed: onToggle,
              height: 56,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCard extends StatefulWidget {
  final WeekTask task;
  final VoidCallback onToggle;

  const _DayCard({required this.task, required this.onToggle});

  @override
  State<_DayCard> createState() => _DayCardState();
}

class _DayCardState extends State<_DayCard> with SingleTickerProviderStateMixin {
  late final AnimationController _tap = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));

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
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          decoration: BoxDecoration(
            color: done ? cream : Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: done ? Border.all(color: successGreen, width: 2.5) : null,
            boxShadow: shadowCard,
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(widget.task.day, style: Theme.of(context).textTheme.bodyMedium),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: done
                        ? const CircleAvatar(radius: 13, backgroundColor: successGreen, child: Icon(Icons.check, color: Colors.white, size: 16))
                        : CircleAvatar(radius: 13, backgroundColor: Colors.black.withValues(alpha: 0.08), child: const Icon(Icons.star, size: 15, color: energyYellow)),
                  ),
                ],
              ),
              const Spacer(),
              Center(child: ArtIcon(taskArtFor(widget.task.emoji), size: 38)),
              const Spacer(),
              Text(widget.task.task, style: Theme.of(context).textTheme.bodyLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
