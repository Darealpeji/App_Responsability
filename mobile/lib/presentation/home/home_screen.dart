import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/week_utils.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../settings/settings_screen.dart';
import '../widgets/game_button.dart';
import '../widgets/level_path.dart';
import '../widgets/star_burst.dart';

const doneBgLight = Color(0xFFFFE5E5);
const doneBgDark = Color(0xFF5C1A1A);

class HomeScreen extends ConsumerStatefulWidget {
  final VoidCallback? onOpenSettings;

  const HomeScreen({super.key, this.onOpenSettings});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final GlobalKey<StarBurstState> _starKey = GlobalKey<StarBurstState>();
  bool _weekCelebrating = false;
  bool _questDismissed = false;

  Future<void> _toggleTask(Week week, WeekTask task) async {
    final repo = ref.read(weeksRepositoryProvider);
    final updated = await repo.setTask(week.weekStart, task.index, !task.done);
    if (!task.done) {
      _starKey.currentState?.burst(big: updated.doneCount == 7);
      if (updated.doneCount == 7) setState(() => _weekCelebrating = true);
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

    ref.listen(statsProvider, (prev, next) {
      final s = next.valueOrNull;
      if (s != null && !s.allQuests.any((q) => q.unlocked) && _questDismissed) {
        setState(() => _questDismissed = false);
      }
    });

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
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(statsProvider);
                ref.invalidate(weekProvider(weekStart));
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Mission Champion', style: Theme.of(context).textTheme.displayLarge?.copyWith(color: primaryBlue)),
                            stats.when(
                              data: (s) => Text('Les responsabilités de ${s.kidName}', style: Theme.of(context).textTheme.bodyMedium),
                              loading: () => Text('Bonne aventure !', style: Theme.of(context).textTheme.bodyMedium),
                              error: (_, __) => Text('Bonne aventure !', style: Theme.of(context).textTheme.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.settings_outlined),
                        onPressed: widget.onOpenSettings ?? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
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
          StarBurst(key: _starKey),
          if (_weekCelebrating)
            _WeekCelebration(onDismiss: () => setState(() => _weekCelebrating = false)),
          if (!_weekCelebrating && stats.hasValue && stats.value!.allQuests.any((q) => q.unlocked) && !_questDismissed)
            _QuestCelebration(
              quest: stats.value!.allQuests.firstWhere((q) => q.unlocked),
              onDismiss: () => setState(() => _questDismissed = true),
            ),
        ],
      ),
    );
  }
}

class _WeekCelebration extends StatelessWidget {
  final VoidCallback onDismiss;

  const _WeekCelebration({required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: cream,
            borderRadius: BorderRadius.circular(28),
            boxShadow: shadowCard,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('⭐', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 8),
              Text('+1 € !', style: Theme.of(context).textTheme.displayLarge?.copyWith(color: adventureRed)),
              const SizedBox(height: 4),
              Text('Semaine parfaite !', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: primaryDark)),
              const SizedBox(height: 20),
              GameButton(label: 'Continuer ▶', onPressed: onDismiss),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestCelebration extends StatelessWidget {
  final Quest quest;
  final VoidCallback onDismiss;

  const _QuestCelebration({required this.quest, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: cream,
            borderRadius: BorderRadius.circular(28),
            boxShadow: shadowCard,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🏁', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 4),
              const Text('🏆', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 12),
              Text(
                'Félicitations, tu as rempli la mission ${quest.name} ! Tu es un champion !',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: primaryDark),
              ),
              const SizedBox(height: 20),
              GameButton(label: 'Génial ! 🎮', onPressed: onDismiss),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestCard extends StatefulWidget {
  final Stats stats;

  const _QuestCard({required this.stats});

  @override
  State<_QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends State<_QuestCard> {
  final PageController _page = PageController();
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quests = widget.stats.allQuests;
    return Container(
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(28),
        boxShadow: shadowCard,
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🗺️', style: TextStyle(fontSize: 30)),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Les grandes quêtes', style: Theme.of(context).textTheme.titleLarge),
              ),
              Text('💰 ${widget.stats.totalEuros} €', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: const Color(0xFFB25E00))),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 96,
            child: PageView.builder(
              controller: _page,
              itemCount: quests.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final q = quests[i];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(q.unlocked ? '🏆' : '🎯', style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            q.unlocked ? '${q.name} — quête réussie !' : '${q.name} : ${q.perfectWeeks}/${q.goalWeeks} semaines parfaites',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: const Color(0xFF5C4A00)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (q.perfectWeeks / q.goalWeeks).clamp(0.0, 1.0),
                        minHeight: 14,
                        backgroundColor: const Color(0xFFEAD9A0),
                        valueColor: AlwaysStoppedAnimation<Color>(q.unlocked ? adventureRed : energyYellow),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      q.startWeek != null
                          ? 'Comptée depuis ${weekLabel(q.startWeek!)} • glisse ➡️ pour voir les autres quêtes'
                          : 'Glisse ➡️ pour voir les autres quêtes',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF5C4A00)),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < quests.length; i++)
                Container(
                  width: i == _index ? 20 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i == _index ? adventureRed : const Color(0xFFEAD9A0),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('Cette semaine : ${widget.stats.currentDoneCount}/7 ⭐', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF5C4A00))),
              const Spacer(),
              if (widget.stats.perfectWeeks > 0) Text('🔥 ${widget.stats.perfectWeeks} parfaite(s)', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF5C4A00))),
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
        child: Center(child: Text(label, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: onTap == null ? gray : primaryBlue))),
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final todayTask = isCurrent && todayIndex < week.tasks.length ? week.tasks[todayIndex] : null;
    final others = week.tasks.where((t) => t != todayTask).toList();
    return Column(
      children: [
        LevelPath(week: week, isCurrent: isCurrent, todayIndex: todayIndex, onToggle: onToggle),
        const SizedBox(height: 14),
        if (todayTask != null) _TodayCard(task: todayTask, onToggle: () => onToggle(todayTask)),
        if (todayTask != null) const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 148,
          ),
          itemCount: others.length,
          itemBuilder: (context, i) => _DayCard(task: others[i], onToggle: () => onToggle(others[i])),
        ),
        const SizedBox(height: 14),
        Text(
          week.doneCount == 7 ? '⭐ Semaine parfaite ! +1 € ⭐' : '${week.doneCount}/7 responsabilités validées',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: week.doneCount == 7 ? adventureRed : null),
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = done ? (dark ? doneBgDark : doneBgLight) : Theme.of(context).colorScheme.surface;
    final textColor = done ? (dark ? Colors.white : const Color(0xFFB71C1C)) : Theme.of(context).colorScheme.onSurface;
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: done ? adventureRed : orange, width: 3),
        boxShadow: shadowCard,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: done ? adventureRed : orange, borderRadius: BorderRadius.circular(999)),
                child: Text('RESPONSABILITÉ DU JOUR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.5)),
              ),
              const Spacer(),
              Text(task.day, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textColor.withValues(alpha: 0.7))),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(color: dark ? darkCard : cream, borderRadius: BorderRadius.circular(20)),
                child: Center(child: Text(task.emoji, style: const TextStyle(fontSize: 32))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(task.task, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: textColor), maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GameButton.success(
            label: done ? '✔ VALIDÉE !' : 'JE VALIDE !',
            onPressed: onToggle,
            height: 56,
            fontSize: 16,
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = done ? (dark ? doneBgDark : doneBgLight) : Theme.of(context).colorScheme.surface;
    final textColor = done ? (dark ? Colors.white : const Color(0xFFB71C1C)) : Theme.of(context).colorScheme.onSurface;
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 0.94).animate(CurvedAnimation(parent: _tap, curve: Curves.easeOut)),
      child: GestureDetector(
        onTap: _onTap,
        child: SizedBox(
          height: 148,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 143,
                child: Container(
                  decoration: BoxDecoration(
                    color: Color.lerp(cardBg, Colors.black, 0.22),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 143,
                child: Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: done ? Border.all(color: adventureRed, width: 2.5) : null,
                    boxShadow: shadowCard,
                  ),
                  padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(widget.task.day, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textColor.withValues(alpha: 0.75))),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: done
                        ? const CircleAvatar(radius: 13, backgroundColor: adventureRed, child: Icon(Icons.check, color: Colors.white, size: 16))
                        : CircleAvatar(radius: 13, backgroundColor: dark ? darkCard : const Color(0xFFE5E5EA), child: const Icon(Icons.star, size: 15, color: energyYellow)),
                  ),
                ],
              ),
              const Spacer(),
              Center(child: Text(widget.task.emoji, style: const TextStyle(fontSize: 30))),
              const Spacer(),
              Text(
                widget.task.task,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: textColor),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    ],
  ),
  ),
      ),
    );
  }
}
