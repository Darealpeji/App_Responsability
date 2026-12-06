import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/week_utils.dart';
import 'api_client.dart';
import 'models.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(const FlutterSecureStorage());
});

class AuthRepository {
  final ApiClient api;

  AuthRepository(this.api);

  Future<UserSession> register(String name, String email, String password, {String? inviteCode}) async {
    final data = await api.post('/api/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      if (inviteCode != null && inviteCode.isNotEmpty) 'inviteCode': inviteCode,
    });
    final session = UserSession.fromLoginJson(data, data['accessToken'], data['refreshToken']);
    await api.saveSession(session.accessToken, session.refreshToken);
    return session;
  }

  Future<UserSession> login(String email, String password) async {
    final data = await api.post('/api/auth/login', {'email': email, 'password': password});
    final session = UserSession.fromLoginJson(data, data['accessToken'], data['refreshToken']);
    await api.saveSession(session.accessToken, session.refreshToken);
    return session;
  }

  Future<void> logout() async {
    final refreshToken = await api.storage.read(key: 'refreshToken');
    if (refreshToken != null) {
      try {
        await api.post('/api/auth/logout', {'refreshToken': refreshToken});
      } catch (_) {}
    }
    await api.clearSession();
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

class FamilyRepository {
  final ApiClient api;

  FamilyRepository(this.api);

  Future<FamilyInfo> getFamily() async => FamilyInfo.fromJson(await api.get('/api/family'));

  Future<FamilyInfo> updateSettings({String? kidName, int? switchGoalWeeks}) async {
    return FamilyInfo.fromJson(await api.put('/api/family', {
      if (kidName != null) 'kidName': kidName,
      if (switchGoalWeeks != null) 'switchGoalWeeks': switchGoalWeeks,
    }));
  }
}

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  return FamilyRepository(ref.watch(apiClientProvider));
});

final familyProvider = FutureProvider<FamilyInfo>((ref) {
  return ref.watch(familyRepositoryProvider).getFamily();
});

class WeeksRepository {
  final ApiClient api;

  WeeksRepository(this.api);

  Future<Week> getWeek(String weekStart) async => Week.fromJson(await api.get('/api/weeks/$weekStart'));

  Future<Week> setTask(String weekStart, int index, bool done) async {
    return Week.fromJson(await api.put('/api/weeks/$weekStart/tasks/$index', {'done': done}));
  }

  Future<Week> resetWeek(String weekStart) async => Week.fromJson(await api.post('/api/weeks/$weekStart/reset'));
}

final weeksRepositoryProvider = Provider<WeeksRepository>((ref) {
  return WeeksRepository(ref.watch(apiClientProvider));
});

final selectedWeekProvider = StateProvider<String>((ref) => weekKeyOf(DateTime.now()));

final weekProvider = FutureProvider.family<Week, String>((ref, weekStart) {
  return ref.watch(weeksRepositoryProvider).getWeek(weekStart);
});

class StatsRepository {
  final ApiClient api;

  StatsRepository(this.api);

  Future<Stats> getStats() async => Stats.fromJson(await api.get('/api/stats'));
}

final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  return StatsRepository(ref.watch(apiClientProvider));
});

final statsProvider = FutureProvider<Stats>((ref) {
  return ref.watch(statsRepositoryProvider).getStats();
});

class QuestsRepository {
  final ApiClient api;

  QuestsRepository(this.api);

  Future<List<Quest>> listQuests() async {
    final data = await api.get('/api/quests');
    return (data['quests'] as List).map((q) => Quest.fromJson(q as Map<String, dynamic>)).toList();
  }

  Future<Quest> addQuest(String name, int goalWeeks) async {
    return Quest.fromJson(await api.post('/api/quests', {'name': name, 'goalWeeks': goalWeeks}));
  }

  Future<void> deleteQuest(int id) async {
    await api.dio.delete('/api/quests/$id');
  }
}

final questsRepositoryProvider = Provider<QuestsRepository>((ref) {
  return QuestsRepository(ref.watch(apiClientProvider));
});

final questsProvider = FutureProvider<List<Quest>>((ref) {
  return ref.watch(questsRepositoryProvider).listQuests();
});
