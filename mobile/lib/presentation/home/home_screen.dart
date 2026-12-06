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
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: stats.when(
          data: (s) => Text('⭐ Missions de ${s.kidName}'),
          loading: () => const Text('⭐ Missions du champion'),
          error: (_, __) => const Text('⭐ Missions du champion'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark ? [nightNavy, const Color(0xFF1B2A4A)] : [skyLight, const Color(0xFF8ECAE6)],
              ),
            ),
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(statsProvider);
                  ref.invalidate(weekProvider(weekStart));
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    stats.when(
                      data: (s) => _StatsBar(stats: s),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 12),
                    if (stats.hasValue && stats.value!.switchUnlocked) _SwitchBanner(),
                    _WeekNav(weekStart: weekStart, isCurrent: isCurrent),
                    const SizedBox(height: 12),
                    week.when(
                      data: (w) => _WeekView(week: w, onToggle: (t) => _toggleTask(w, t)),
                      loading: () => const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator())),
                      error: (e, _) => Center(child: Text('Erreur: $e')),
                    ),
                  ],
                ),
              ),
            ),
          ),
          StarBurst(key: _starKey),
        ],
      ),
    );
  }
}

class _StatsBar extends StatelessWidget {
  final Stats stats;

  const _StatsBar({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatChip(emoji: '💰', value: '${stats.totalEuros} €', label: 'Trésor'),
        const SizedBox(width: 8),
        _StatChip(emoji: '⭐', value: '${stats.currentDoneCount}/7', label: 'Cette semaine'),
        const SizedBox(width: 8),
        _StatChip(emoji: '🏆', value: '${stats.perfectWeeks}/${stats.switchGoalWeeks}', label: 'Semaines parfaites'),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;

  const _StatChip({required this.emoji, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              Text(value, style: displayFont(fontSize: 17)),
              Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [coinYellow, coinOrange]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: marioRed, width: 3),
        boxShadow: [BoxShadow(color: coinOrange.withValues(alpha: 0.5), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Text(
        '🎮 NIVEAU TERMINÉ ! Droit de jouer à la Switch !',
        textAlign: TextAlign.center,
        style: displayFont(fontSize: 18, color: nightNavy),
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
        IconButton.filled(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => ref.read(selectedWeekProvider.notifier).state = addDaysToWeek(weekStart, -7),
        ),
        const SizedBox(width: 8),
        Text(weekLabel(weekStart), style: displayFont(fontSize: 14)),
        const SizedBox(width: 8),
        IconButton.filled(
          icon: const Icon(Icons.chevron_right),
          onPressed: isCurrent ? null : () => ref.read(selectedWeekProvider.notifier).state = addDaysToWeek(weekStart, 7),
        ),
      ],
    );
  }
}

class _WeekView extends StatelessWidget {
  final Week week;
  final void Function(WeekTask) onToggle;

  const _WeekView({required this.week, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final pct = week.doneCount / 7;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: grassGreen, width: 3),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 22,
              backgroundColor: Colors.grey.shade300,
              valueColor: const AlwaysStoppedAnimation<Color>(grassGreen),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            week.doneCount == 7 ? '⭐ SEMAINE PARFAITE ! +1 € ⭐' : '${week.doneCount}/7 missions validées',
            style: displayFont(fontSize: 15, color: week.doneCount == 7 ? grassGreen : null),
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
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                mainAxisExtent: 210,
              ),
              itemCount: week.tasks.length,
              itemBuilder: (context, i) {
                final t = week.tasks[i];
                return _TaskCard(task: t, onToggle: () => onToggle(t));
              },
            );
          },
        ),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  final WeekTask task;
  final VoidCallback onToggle;

  const _TaskCard({required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final done = task.done;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: done ? (dark ? const Color(0xFF14532D) : const Color(0xFFD8F3DC)) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: done ? grassGreen : (dark ? coinYellow : marioBlue), width: 3),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: dark ? coinYellow : marioRed,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(task.day.toUpperCase(), style: displayFont(fontSize: 13, color: dark ? nightNavy : Colors.white)),
                ),
                const SizedBox(height: 6),
                Text(task.emoji, style: const TextStyle(fontSize: 40)),
                const SizedBox(height: 4),
                Text(task.task, textAlign: TextAlign.center, style: bodyFont(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: onToggle,
                  style: FilledButton.styleFrom(
                    backgroundColor: done ? grassGreen : marioRed,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(done ? '✔ VALIDÉ !' : 'À FAIRE !'),
                ),
              ],
            ),
          ),
          if (done)
            const Positioned(
              top: 8,
              right: 10,
              child: Text('⭐', style: TextStyle(fontSize: 26)),
            ),
        ],
      ),
    );
  }
}
