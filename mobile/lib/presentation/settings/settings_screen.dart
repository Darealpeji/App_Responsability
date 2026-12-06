import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../core/theme.dart';
import '../../data/api_client.dart';
import '../../data/repositories.dart';
import '../widgets/game_button.dart';
import '../widgets/game_card.dart';
import '../widgets/illustrations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _kidName = TextEditingController();
  final _questName = TextEditingController();
  final _questWeeks = TextEditingController();
  final List<TextEditingController> _taskCtrls = List.generate(7, (_) => TextEditingController());
  bool _saving = false;
  bool _savingTasks = false;

  @override
  void dispose() {
    _kidName.dispose();
    _questName.dispose();
    _questWeeks.dispose();
    for (final c in _taskCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(familyRepositoryProvider).updateSettings(
            kidName: _kidName.text.trim(),
            );
      ref.invalidate(familyProvider);
      ref.invalidate(statsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                ArtIcon(Art.check, size: 20, color: Colors.white),
                SizedBox(width: 8),
                Text('Réglages enregistrés'),
              ],
            ),
            backgroundColor: adventureRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveTasks() async {
    setState(() => _savingTasks = true);
    try {
      final names = _taskCtrls.map((c) => c.text.trim()).toList();
      if (names.any((n) => n.isEmpty)) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chaque responsabilité doit avoir un nom')));
        return;
      }
      await ref.read(familyRepositoryProvider).updateSettings(taskNames: names);
      ref.invalidate(familyProvider);
      ref.invalidate(weekProvider);
      ref.invalidate(statsProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Responsabilités enregistrées')));
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _savingTasks = false);
    }
  }

  Future<void> _addQuest() async {
    final name = _questName.text.trim();
    final weeks = int.tryParse(_questWeeks.text.trim());
    if (name.isEmpty || weeks == null || weeks < 1 || weeks > 52) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Donne un nom et un nombre de semaines entre 1 et 52')));
      return;
    }
    try {
      await ref.read(questsRepositoryProvider).addQuest(name, weeks);
      _questName.clear();
      _questWeeks.clear();
      ref.invalidate(questsProvider);
      ref.invalidate(statsProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Quête « $name » ajoutée !')));
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _deleteQuest(int id) async {
    await ref.read(questsRepositoryProvider).deleteQuest(id);
    ref.invalidate(questsProvider);
    ref.invalidate(statsProvider);
  }

  Future<void> _logout() async {
    await ref.read(authRepositoryProvider).logout();
    ref.invalidate(bootstrapProvider);
  }

  @override
  Widget build(BuildContext context) {
    final family = ref.watch(familyProvider);
    return Scaffold(
      body: SafeArea(
        child: family.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Erreur: $e')),
          data: (f) {
            _kidName.text = _kidName.text.isEmpty ? f.kidName : _kidName.text;
            for (var i = 0; i < 7; i++) {
              final name = i < f.taskNames.length ? f.taskNames[i] : '';
              if (_taskCtrls[i].text.isEmpty) _taskCtrls[i].text = name;
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Row(
                  children: [
                    const ArtIcon(Art.gear, size: 30, color: primaryBlue),
                    const SizedBox(width: 10),
                    Text('Réglages famille', style: Theme.of(context).textTheme.displayLarge),
                  ],
                ),
                const SizedBox(height: 16),
                GameCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Le champion', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _kidName,
                        decoration: const InputDecoration(labelText: "Prénom de l'enfant"),
                      ),
                      const SizedBox(height: 12),
                      const SizedBox(height: 16),
                      GameButton(
                        label: _saving ? '…' : 'Enregistrer',
                        onPressed: _saving ? null : _save,
                        icon: const ArtIcon(Art.check, size: 20, color: textDark),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GameCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const ArtIcon(Art.sparkle, size: 22, color: energyYellow),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text("Code d'invitation (à donner à l'autre parent)", style: Theme.of(context).textTheme.titleMedium),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy),
                            color: primaryBlue,
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: f.inviteCode));
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copié')));
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SelectableText(
                        f.inviteCode,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 6, color: primaryDark),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GameCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('📋', style: TextStyle(fontSize: 22)),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Responsabilités journalières', style: Theme.of(context).textTheme.titleLarge)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < 7; i++) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TextField(
                            controller: _taskCtrls[i],
                            decoration: InputDecoration(labelText: 'Jour ${i + 1}'),
                          ),
                        ),
                      ],
                      GameButton.secondary(
                        label: _savingTasks ? '…' : 'Enregistrer les responsabilités',
                        onPressed: _savingTasks ? null : _saveTasks,
                        icon: const ArtIcon(Art.check, size: 20, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Consumer(
                  builder: (context, ref2, _) {
                    final quests = ref2.watch(questsProvider);
                    return GameCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('🗺️', style: TextStyle(fontSize: 22)),
                              const SizedBox(width: 8),
                              Expanded(child: Text('Grandes quêtes', style: Theme.of(context).textTheme.titleLarge)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          quests.when(
                            data: (list) => Column(
                              children: [
                                if (list.isEmpty) Text('Aucune quête personnalisée pour le moment.', style: Theme.of(context).textTheme.bodyMedium),
                                for (final q in list)
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: Text(q.unlocked ? '🏆' : '🎯', style: const TextStyle(fontSize: 22)),
                                    title: Text(q.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                                    subtitle: Text('${q.perfectWeeks}/${q.goalWeeks} semaines parfaites'),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete_outline, color: adventureRed),
                                      onPressed: () => _deleteQuest(q.id),
                                    ),
                                  ),
                              ],
                            ),
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _questName,
                            decoration: const InputDecoration(labelText: 'Nom de la nouvelle quête (ex. « Un vélo »))'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _questWeeks,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(labelText: 'Semaines parfaites à atteindre'),
                          ),
                          const SizedBox(height: 16),
                          GameButton.secondary(
                            label: 'Ajouter la quête',
                            onPressed: _addQuest,
                            icon: const Icon(Icons.add, color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                GameCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Membres de la famille', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      for (final m in f.members)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(child: Icon(Icons.person)),
                          title: Text(m.name),
                          subtitle: Text(m.email),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GameButton.danger(
                  label: 'Se déconnecter',
                  onPressed: _logout,
                  icon: const Icon(Icons.logout, color: Colors.white, size: 20),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
