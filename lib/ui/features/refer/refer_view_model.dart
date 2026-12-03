import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/repositories/playmint_repository.dart';
import '../../../data/services/share_service.dart';
import '../../../domain/models/app_state_snapshot.dart';
import '../../../domain/models/referral_entry.dart';

/// ViewModel managing referral code sharing, invite application, and tier rewards.
class ReferViewModel extends ChangeNotifier {
  ReferViewModel({
    required PlayMintRepository repository,
    required ShareService shareService,
  })  : _repository = repository,
        _shareService = shareService {
    _repository.addListener(_onRepoChanged);
  }

  final PlayMintRepository _repository;
  final ShareService _shareService;

  AppStateSnapshot get snapshot => _repository.snapshot;
  String get referralCode => snapshot.profile.referralCode;
  String? get appliedReferralCode => snapshot.profile.appliedReferralCode;
  List<ReferralFriend> get referrals => snapshot.referrals;

  int get totalReferralCoins {
    var total = 0;
    for (final friend in snapshot.referrals) {
      total += friend.bonusCoins;
    }
    return total;
  }

  String get inviteMessage =>
      'Play 7 fun mini-games and earn rewards on ${AppConstants.appName}! '
      'Use my referral code $referralCode to get +${AppConstants.referralWelcomeBonusCoins} bonus coins right away.';

  Future<void> copyCode() => _shareService.copyToClipboard(referralCode);

  Future<bool> shareInvite() => _shareService.shareText(text: inviteMessage);

  Future<ActionResult<int>> applyCode(String code) =>
      _repository.applyReferralCode(code);

  Future<ActionResult<int>> simulateFriendJoined() =>
      _repository.recordFriendReferral();

  Future<ActionResult<int>> claimMilestone(String milestoneId) =>
      _repository.claimReferralMilestone(milestoneId);

  void _onRepoChanged() => notifyListeners();

  @override
  void dispose() {
    _repository.removeListener(_onRepoChanged);
    super.dispose();
  }
}
