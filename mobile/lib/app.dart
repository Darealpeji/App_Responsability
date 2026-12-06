import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'data/api_client.dart';
import 'data/models.dart';
import 'data/repositories.dart';
import 'presentation/auth/auth_screen.dart';
import 'presentation/home/home_screen.dart';

final bootstrapProvider = FutureProvider<UserSession?>((ref) async {
  final api = ref.watch(apiClientProvider);
  if (!await api.hasSession()) return null;
  try {
    final data = await api.get('/api/auth/me');
    final user = data['user'] as Map<String, dynamic>;
    return UserSession(
      id: user['id'] as int,
      name: user['name'] as String,
      email: user['email'] as String,
      familyId: user['familyId'] as int,
      accessToken: (await api.storage.read(key: 'accessToken'))!,
      refreshToken: (await api.storage.read(key: 'refreshToken'))!,
    );
  } catch (_) {
    await api.clearSession();
    return null;
  }
});

class MissionsApp extends ConsumerWidget {
  const MissionsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boot = ref.watch(bootstrapProvider);
    return MaterialApp(
      title: 'Les missions du champion',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.system,
      home: boot.when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, __) => const AuthScreen(),
        data: (session) => session == null ? const AuthScreen() : const HomeScreen(),
      ),
    );
  }
}
