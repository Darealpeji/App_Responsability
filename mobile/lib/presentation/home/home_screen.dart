import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/week_utils.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _toggleTask(WidgetRef ref, Week week, WeekTask task) async {
    final repo = ref.read(weeksRepositoryProvider);
    await repo.setTask(week.weekStart, task.index, !task.done);
    ref.invalidate(weekProvider(week.weekStart));
    ref.invalidate(statsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider);
    final weekStart = ref.watch(selectedWeekProvider);
    final week = ref.watch(weekProvider(weekStart));
    final today = weekKeyOf(DateTime.now());
    final isCurrent = weekStart == today;

    return Scaffold(
      appBar: AppBar(
        title: stats.when(
          data: (s) => Text('⭐ Missions de ${s.kidName}'),
          loading: () => const Text('⭐ Les missions du champion'),
          error: (_, __) => const Text('⭐ Les missions du champion'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: RefreshIndicator(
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
            if (stats.hasValue && stats.value!.switchUnlocked)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFFFB703), Color(0xFFFB8500)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '🎮 Objectif atteint ! Droit de jouer à la Switch !',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E2A4A)),
                ),
              ),
            _WeekNav(weekStart: weekStart, isCurrent: isCurrent),
            const SizedBox(height: 12),
            week.when(
              data: (w) => _WeekView(week: w, onToggle: (t) => _toggleTask(ref, w, t)),
              loading: () => const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator())),
              error: (e, _) => Center(child: Text('Erreur: $e')),
            ),
          ],
        ),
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
        _StatChip(value: '${stats.totalEuros} €', label: 'Total gagné'),
        const SizedBox(width: 8),
        _StatChip(value: '${stats.currentDoneCount}/7', label: 'Cette semaine'),
        const SizedBox(width: 8),
        _StatChip(value: '${stats.perfectWeeks}/${stats.switchGoalWeeks}', label: 'Semaines parfaites'),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String value;
  final String label;

  const _StatChip({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            children: [
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ),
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
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => ref.read(selectedWeekProvider.notifier).state = addDaysToWeek(weekStart, -7),
        ),
        Text(weekLabel(weekStart), style: const TextStyle(fontWeight: FontWeight.bold)),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: isCurrent
              ? null
              : () => ref.read(selectedWeekProvider.notifier).state = addDaysToWeek(weekStart, 7),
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
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 26,
            backgroundColor: Colors.grey.shade300,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            week.doneCount == 7 ? 'Semaine parfaite ! +1 € 🎉' : '${week.doneCount}/7 missions faites',
            style: const TextStyle(fontWeight: FontWeight.bold),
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
                mainAxisExtent: 190,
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
    return Card(
      color: done ? const Color(0xFFE6F9F6) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: done ? const BorderSide(color: Color(0xFF2EC4B6), width: 3) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(task.day, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4361EE))),
            Text(task.emoji, style: const TextStyle(fontSize: 36)),
            Text(task.task, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: onToggle,
              style: FilledButton.styleFrom(
                backgroundColor: done ? const Color(0xFF2EC4B6) : null,
              ),
              child: Text(done ? '✔ Fait !' : 'À faire'),
            ),
          ],
        ),
      ),
    );
  }
}
