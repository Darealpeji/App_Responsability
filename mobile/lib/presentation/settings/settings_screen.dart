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
  final _goal = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _kidName.dispose();
    _goal.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(familyRepositoryProvider).updateSettings(
            kidName: _kidName.text.trim(),
            switchGoalWeeks: int.tryParse(_goal.text.trim()),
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
            backgroundColor: successGreen,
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
            _goal.text = _goal.text.isEmpty ? f.switchGoalWeeks.toString() : _goal.text;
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
                      TextField(
                        controller: _goal,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'Semaines parfaites pour débloquer la Switch',
                        ),
                      ),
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
