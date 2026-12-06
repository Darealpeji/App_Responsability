import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../core/theme.dart';
import '../../data/api_client.dart';
import '../../data/repositories.dart';
import '../widgets/game_button.dart';
import '../widgets/illustrations.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isRegister = false;
  bool _loading = false;
  String? _error;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _invite = TextEditingController();

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(authRepositoryProvider);
      if (_isRegister) {
        await repo.register(_name.text.trim(), _email.text.trim(), _password.text, inviteCode: _invite.text.trim());
      } else {
        await repo.login(_email.text.trim(), _password.text);
      }
      ref.invalidate(bootstrapProvider);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Erreur inattendue, réessaie');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark ? [darkBg, darkBg2] : [skyColor, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: shadowCard,
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const ArtIcon(Art.sparkle, size: 26, color: energyYellow),
                        const SizedBox(width: 8),
                        Text(
                          'Missions du ',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: primaryDark),
                        ),
                        Text(
                          'champion',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: primaryBlue),
                        ),
                        const SizedBox(width: 8),
                        const ArtIcon(Art.star, size: 24, color: energyYellow),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isRegister ? 'Crée ta famille' : 'Reprends ton aventure',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    if (_isRegister)
                      TextField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Ton prénom'),
                      ),
                    if (_isRegister) const SizedBox(height: 12),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Mot de passe (8 caractères min.)'),
                    ),
                    if (_isRegister) const SizedBox(height: 12),
                    if (_isRegister)
                      TextField(
                        controller: _invite,
                        decoration: const InputDecoration(labelText: "Code d'invitation (si ta famille existe déjà)"),
                      ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: adventureRed, fontWeight: FontWeight.w700)),
                    ],
                    const SizedBox(height: 20),
                    GameButton(
                      label: _loading ? '…' : (_isRegister ? "C'est parti !" : 'Se connecter'),
                      icon: const ArtIcon(Art.star, size: 20, color: textDark),
                      onPressed: _loading ? null : _submit,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => setState(() => _isRegister = !_isRegister),
                      child: Text(
                        _isRegister ? 'Déjà un compte ? Se connecter' : 'Pas encore de compte ? Créer la famille',
                        style: const TextStyle(color: primaryBlue, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
