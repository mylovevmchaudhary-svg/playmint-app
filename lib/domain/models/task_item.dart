/// Distinguishes daily repeatable missions from one-time progression milestones.
enum TaskKind {
  daily('daily'),
  milestone('milestone');

  const TaskKind(this.key);
  final String key;

  static TaskKind fromKey(String key) {
    return TaskKind.values.firstWhere(
      (e) => e.key == key,
      orElse: () => TaskKind.daily,
    );
  }
}

/// Helps the Task screen guide the user directly to the relevant tab or game.
enum TaskActionTarget {
  anyGame('any_game'),
  arcadeScore('arcade_score'),
  puzzleWin('puzzle_win'),
  luckPlay('luck_play'),
  referFriend('refer_friend'),
  completeProfile('complete_profile'),
  playAllSeven('play_all_seven'),
  earn500('earn_500');

  const TaskActionTarget(this.key);
  final String key;

  static TaskActionTarget fromKey(String key) {
    return TaskActionTarget.values.firstWhere(
      (e) => e.key == key,
      orElse: () => TaskActionTarget.anyGame,
    );
  }
}

/// Represents a mission or achievement that awards coins upon completion.
class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardCoins,
    required this.progress,
    required this.target,
    required this.isClaimed,
    required this.kind,
    required this.actionTarget,
  });

  final String id;
  final String title;
  final String description;
  final int rewardCoins;
  final int progress;
  final int target;
  final bool isClaimed;
  final TaskKind kind;
  final TaskActionTarget actionTarget;

  bool get isCompleted => progress >= target;
  bool get isClaimable => isCompleted && !isClaimed;
  double get progressRatio => target <= 0 ? 1.0 : (progress / target).clamp(0.0, 1.0);

  TaskItem copyWith({
    int? progress,
    bool? isClaimed,
  }) {
    return TaskItem(
      id: id,
      title: title,
      description: description,
      rewardCoins: rewardCoins,
      progress: progress ?? this.progress,
      target: target,
      isClaimed: isClaimed ?? this.isClaimed,
      kind: kind,
      actionTarget: actionTarget,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'rewardCoins': rewardCoins,
        'progress': progress,
        'target': target,
        'isClaimed': isClaimed,
        'kind': kind.key,
        'actionTarget': actionTarget.key,
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      rewardCoins: (json['rewardCoins'] as num?)?.toInt() ?? 0,
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      target: (json['target'] as num?)?.toInt() ?? 1,
      isClaimed: (json['isClaimed'] as bool?) ?? false,
      kind: TaskKind.fromKey((json['kind'] as String?) ?? 'daily'),
      actionTarget: TaskActionTarget.fromKey(
        (json['actionTarget'] as String?) ?? 'any_game',
      ),
    );
  }
}

/// Tracks the user's 7-day daily check-in streak.
class DailyCheckInState {
  const DailyCheckInState({
    required this.streakDay,
    required this.lastClaimDateIso,
  });

  /// Number of days claimed in current 7-day cycle (0..7).
  final int streakDay;

  /// Local ISO date string (`yyyy-MM-dd`) of last daily check-in claim.
  final String lastClaimDateIso;

  bool canClaimToday(String todayIso) => lastClaimDateIso != todayIso;

  DailyCheckInState copyWith({
    int? streakDay,
    String? lastClaimDateIso,
  }) {
    return DailyCheckInState(
      streakDay: streakDay ?? this.streakDay,
      lastClaimDateIso: lastClaimDateIso ?? this.lastClaimDateIso,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'streakDay': streakDay,
        'lastClaimDateIso': lastClaimDateIso,
      };

  factory DailyCheckInState.fromJson(Map<String, dynamic> json) {
    return DailyCheckInState(
      streakDay: ((json['streakDay'] as num?)?.toInt() ?? 0).clamp(0, 7),
      lastClaimDateIso: (json['lastClaimDateIso'] as String?) ?? '',
    );
  }
}
