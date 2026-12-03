import 'package:flutter/foundation.dart';

import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/app_state_snapshot.dart';
import '../../../domain/models/user_profile.dart';

/// ViewModel managing user identity, rank progress, game stats, and app settings.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({required PlayMintRepository repository})
      : _repository = repository {
    _repository.addListener(_onRepoChanged);
  }

  final PlayMintRepository _repository;

  AppStateSnapshot get snapshot => _repository.snapshot;
  UserProfile get profile => snapshot.profile;
  UserRank get rank => UserRank.forLifetimeCoins(snapshot.lifetimeEarnedCoins);

  double get rankProgress {
    final currentRank = rank;
    final next = currentRank.nextRank;
    if (next == null) return 1.0;
    final span = next.minCoins - currentRank.minCoins;
    if (span <= 0) return 1.0;
    return ((snapshot.lifetimeEarnedCoins - currentRank.minCoins) / span)
        .clamp(0.0, 1.0);
  }

  Future<ActionResult<void>> updateProfile({
    required String displayName,
    required String handle,
    required String avatarEmoji,
    required String upiId,
  }) {
    return _repository.updateProfile(
      displayName: displayName,
      handle: handle,
      avatarEmoji: avatarEmoji,
      upiId: upiId,
    );
  }

  Future<void> setDarkMode(bool value) =>
      _repository.updateSettings(isDarkMode: value);

  Future<void> setHaptics(bool value) =>
      _repository.updateSettings(hapticsEnabled: value);

  Future<void> setSoundEffects(bool value) =>
      _repository.updateSettings(soundEffectsEnabled: value);

  Future<void> setNotifications(bool value) =>
      _repository.updateSettings(notificationsEnabled: value);

  Future<void> resetAllData() => _repository.resetAllData();

  void _onRepoChanged() => notifyListeners();

  @override
  void dispose() {
    _repository.removeListener(_onRepoChanged);
    super.dispose();
  }
}
