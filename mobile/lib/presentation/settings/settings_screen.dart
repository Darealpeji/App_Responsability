import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../data/api_client.dart';
import '../../data/repositories.dart';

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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Réglages enregistrés')));
        Navigator.of(context).pop();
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
      appBar: AppBar(title: const Text('Réglages famille')),
      body: family.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (f) {
          _kidName.text = _kidName.text.isEmpty ? f.kidName : _kidName.text;
          _goal.text = _goal.text.isEmpty ? f.switchGoalWeeks.toString() : _goal.text;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _kidName,
                decoration: const InputDecoration(labelText: "Prénom de l'enfant", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _goal,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Semaines parfaites pour débloquer la Switch',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _saving ? null : _save, child: const Text('Enregistrer')),
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.group_add),
                  title: const Text("Code d'invitation (à donner à l'autre parent)"),
                  subtitle: SelectableText(
                    f.inviteCode,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 4),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: f.inviteCode));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copié')));
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    const ListTile(title: Text('Membres de la famille', style: TextStyle(fontWeight: FontWeight.bold))),
                    for (final m in f.members) ListTile(leading: const Icon(Icons.person), title: Text(m.name), subtitle: Text(m.email)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter'),
              ),
            ],
          );
        },
      ),
    );
  }
}
