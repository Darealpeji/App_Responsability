class UserSession {
  final int id;
  final String name;
  final String email;
  final int familyId;
  final String accessToken;
  final String refreshToken;

  UserSession({
    required this.id,
    required this.name,
    required this.email,
    required this.familyId,
    required this.accessToken,
    required this.refreshToken,
  });

  factory UserSession.fromLoginJson(Map<String, dynamic> json, String accessToken, String refreshToken) {
    final user = json['user'] as Map<String, dynamic>;
    return UserSession(
      id: user['id'] as int,
      name: user['name'] as String,
      email: user['email'] as String,
      familyId: user['familyId'] as int,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }
}

class FamilyInfo {
  final int id;
  final String name;
  final String kidName;
  final int switchGoalWeeks;
  final String inviteCode;
  final List<Member> members;

  FamilyInfo({
    required this.id,
    required this.name,
    required this.kidName,
    required this.switchGoalWeeks,
    required this.inviteCode,
    required this.members,
  });

  factory FamilyInfo.fromJson(Map<String, dynamic> json) => FamilyInfo(
        id: json['id'] as int,
        name: json['name'] as String,
        kidName: json['kidName'] as String,
        switchGoalWeeks: json['switchGoalWeeks'] as int,
        inviteCode: json['inviteCode'] as String,
        members: (json['members'] as List)
            .map((m) => Member.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}

class Member {
  final int id;
  final String name;
  final String email;

  Member({required this.id, required this.name, required this.email});

  factory Member.fromJson(Map<String, dynamic> json) => Member(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
      );
}

class WeekTask {
  final int index;
  final String day;
  final String emoji;
  final String task;
  final bool done;

  WeekTask({
    required this.index,
    required this.day,
    required this.emoji,
    required this.task,
    required this.done,
  });

  factory WeekTask.fromJson(Map<String, dynamic> json) => WeekTask(
        index: json['index'] as int,
        day: json['day'] as String,
        emoji: json['emoji'] as String,
        task: json['task'] as String,
        done: json['done'] as bool,
      );
}

class Week {
  final String weekStart;
  final bool perfectAwarded;
  final int doneCount;
  final List<WeekTask> tasks;

  Week({
    required this.weekStart,
    required this.perfectAwarded,
    required this.doneCount,
    required this.tasks,
  });

  factory Week.fromJson(Map<String, dynamic> json) => Week(
        weekStart: json['weekStart'] as String,
        perfectAwarded: json['perfectAwarded'] as bool,
        doneCount: json['doneCount'] as int,
        tasks: (json['tasks'] as List)
            .map((t) => WeekTask.fromJson(t as Map<String, dynamic>))
            .toList(),
      );
}

class Quest {
  final int id;
  final String name;
  final int goalWeeks;
  final int perfectWeeks;
  final bool unlocked;

  Quest({
    required this.id,
    required this.name,
    required this.goalWeeks,
    required this.perfectWeeks,
    required this.unlocked,
  });

  factory Quest.fromJson(Map<String, dynamic> json) => Quest(
        id: json['id'] as int,
        name: json['name'] as String,
        goalWeeks: json['goalWeeks'] as int,
        perfectWeeks: json['perfectWeeks'] as int,
        unlocked: json['unlocked'] as bool,
      );
}

class Stats {
  final String kidName;
  final int totalEuros;
  final int perfectWeeks;
  final int switchGoalWeeks;
  final bool switchUnlocked;
  final int currentDoneCount;
  final List<Quest> quests;

  Stats({
    required this.kidName,
    required this.totalEuros,
    required this.perfectWeeks,
    required this.switchGoalWeeks,
    required this.switchUnlocked,
    required this.currentDoneCount,
    required this.quests,
  });

  factory Stats.fromJson(Map<String, dynamic> json) => Stats(
        kidName: json['kidName'] as String,
        totalEuros: json['totalEuros'] as int,
        perfectWeeks: json['perfectWeeks'] as int,
        switchGoalWeeks: json['switchGoalWeeks'] as int,
        switchUnlocked: json['switchUnlocked'] as bool,
        currentDoneCount: (json['currentWeek'] as Map<String, dynamic>)['doneCount'] as int,
        quests: ((json['quests'] as List?) ?? []).map((q) => Quest.fromJson(q as Map<String, dynamic>)).toList(),
      );

  List<Quest> get allQuests => [
        Quest(
          id: -1,
          name: 'la Switch 🎮',
          goalWeeks: switchGoalWeeks,
          perfectWeeks: perfectWeeks,
          unlocked: switchUnlocked,
        ),
        ...quests,
      ];
}
