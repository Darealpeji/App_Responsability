import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../core/theme.dart';
import '../../data/api_client.dart';
import '../../data/repositories.dart';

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
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E2A4A), Color(0xFF3A506B)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('⭐', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 8),
                      Text(
                        _isRegister ? 'Créer un compte famille' : 'Connexion',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: switchRed),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      if (_isRegister)
                        TextField(
                          controller: _name,
                          decoration: const InputDecoration(labelText: 'Ton prénom', border: OutlineInputBorder()),
                        ),
                      if (_isRegister) const SizedBox(height: 12),
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _password,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Mot de passe (8 caractères min.)', border: OutlineInputBorder()),
                      ),
                      if (_isRegister) const SizedBox(height: 12),
                      if (_isRegister)
                        TextField(
                          controller: _invite,
                          decoration: const InputDecoration(
                            labelText: "Code d'invitation (si ta famille existe déjà)",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: const TextStyle(color: Colors.red)),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _loading ? null : _submit,
                          child: _loading
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : Text(_isRegister ? "S'inscrire" : 'Se connecter'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => setState(() => _isRegister = !_isRegister),
                        child: Text(_isRegister ? 'Déjà un compte ? Se connecter' : 'Pas encore de compte ? Créer la famille'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
