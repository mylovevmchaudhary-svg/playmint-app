import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/app_state_snapshot.dart';
import '../../../domain/models/task_item.dart';

/// ViewModel managing the 7-day check-in streak and daily/milestone missions.
class TaskViewModel extends ChangeNotifier {
  TaskViewModel({required PlayMintRepository repository})
      : _repository = repository {
    _repository.addListener(_onRepoChanged);
  }

  final PlayMintRepository _repository;

  AppStateSnapshot get snapshot => _repository.snapshot;

  List<TaskItem> get dailyTasks =>
      snapshot.tasks.where((t) => t.kind == TaskKind.daily).toList();

  List<TaskItem> get milestoneTasks =>
      snapshot.tasks.where((t) => t.kind == TaskKind.milestone).toList();

  bool get canClaimCheckInToday =>
      snapshot.checkIn.canClaimToday(Formatters.isoDate(DateTime.now()));

  int get nextCheckInReward {
    final dayIdx = snapshot.checkIn.streakDay % 7;
    return AppConstants.dailyCheckInRewards[dayIdx];
  }

  Future<ActionResult<int>> claimDailyCheckIn() =>
      _repository.claimDailyCheckIn();

  Future<ActionResult<int>> claimTask(String taskId) =>
      _repository.claimTask(taskId);

  void _onRepoChanged() => notifyListeners();

  @override
  void dispose() {
    _repository.removeListener(_onRepoChanged);
    super.dispose();
  }
}
