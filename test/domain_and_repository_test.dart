import 'package:flutter_test/flutter_test.dart';
import 'package:playmint_app/core/constants/app_constants.dart';
import 'package:playmint_app/data/repositories/playmint_repository.dart';
import 'package:playmint_app/data/services/local_storage_service.dart';
import 'package:playmint_app/domain/models/app_state_snapshot.dart';
import 'package:playmint_app/domain/models/game_info.dart';
import 'package:playmint_app/domain/models/wallet_transaction.dart';

void main() {
  group('PlayMintRepository', () {
    test('initializes with 7 games, 150 starter coins, and missions', () async {
      final repo = PlayMintRepository(
        storageService: InMemoryStorageService(),
        clock: () => DateTime(2026, 11, 30, 10, 0),
      );
      await repo.initialize();

      expect(GameCatalog.all.length, 7);
      expect(repo.snapshot.coinBalance, 150);
      expect(repo.snapshot.tasks.length, 9);
      expect(repo.snapshot.spinTickets, AppConstants.defaultDailySpins);
      expect(repo.snapshot.scratchTickets, AppConstants.defaultDailyScratches);
    });

    test('recording game outcomes credits wallet, updates stats & unlocks tasks', () async {
      final repo = PlayMintRepository(
        storageService: InMemoryStorageService(),
        clock: () => DateTime(2026, 11, 30, 10, 0),
      );
      await repo.initialize();

      final summary = await repo.recordGameOutcome(
        gameId: GameId.skyCatcher,
        score: 85,
        coinsEarned: 55,
        won: true,
      );

      expect(summary.coinsEarned, 55);
      expect(summary.isNewHighScore, isTrue);
      expect(summary.newlyCompletedTaskTitles, contains('First Match Bonus'));
      expect(summary.newlyCompletedTaskTitles, contains('Arcade Sharpshooter'));
      expect(repo.snapshot.coinBalance, 205);
      expect(repo.snapshot.statFor(GameId.skyCatcher).highScore, 85);

      // Playing a 2nd non-luck game grants +1 bonus spin & scratch ticket.
      final second = await repo.recordGameOutcome(
        gameId: GameId.mathBlitz,
        score: 60,
        coinsEarned: 40,
        won: true,
      );
      expect(second.bonusTicketEarned, isTrue);
      expect(repo.snapshot.spinTickets, AppConstants.defaultDailySpins + 1);

      // Claim unlocked daily task.
      final claimRes = await repo.claimTask('daily_first_play');
      expect(claimRes.ok, isTrue);
      expect(repo.snapshot.coinBalance, 275);
    });

    test('daily check-in awards streak rewards and prevents same-day duplicate', () async {
      var now = DateTime(2026, 11, 30, 9, 0);
      final repo = PlayMintRepository(
        storageService: InMemoryStorageService(),
        clock: () => now,
      );
      await repo.initialize();

      final day1 = await repo.claimDailyCheckIn();
      expect(day1.ok, isTrue);
      expect(day1.data, AppConstants.dailyCheckInRewards[0]);
      expect(repo.snapshot.checkIn.streakDay, 1);

      final duplicate = await repo.claimDailyCheckIn();
      expect(duplicate.ok, isFalse);

      now = DateTime(2026, 12, 1, 9, 0);
      final day2 = await repo.claimDailyCheckIn();
      expect(day2.ok, isTrue);
      expect(day2.data, AppConstants.dailyCheckInRewards[1]);
      expect(repo.snapshot.checkIn.streakDay, 2);
    });

    test('referral code application and withdrawal validation enforce rules', () async {
      final repo = PlayMintRepository(
        storageService: InMemoryStorageService(),
        clock: () => DateTime(2026, 11, 30, 10, 0),
      );
      await repo.initialize();

      // Reject self code
      final selfRes = await repo.applyReferralCode('MINT4829');
      expect(selfRes.ok, isFalse);

      // Accept friend code (+100 Coins)
      final okRes = await repo.applyReferralCode('WELCOME50');
      expect(okRes.ok, isTrue);
      expect(repo.snapshot.coinBalance, 250);

      // Add a friend referral (+250 Coins -> total 500 Coins)
      final friendRes = await repo.recordFriendReferral(friendName: 'Rohan');
      expect(friendRes.ok, isTrue);
      expect(repo.snapshot.coinBalance, 500);

      // Reject invalid UPI ID
      final badUpi = await repo.requestWithdrawal(
        coinsAmount: 500,
        method: PayoutMethod.upi,
        account: 'invalid_upi',
      );
      expect(badUpi.ok, isFalse);

      // Valid UPI withdrawal succeeds
      final validWd = await repo.requestWithdrawal(
        coinsAmount: 500,
        method: PayoutMethod.upi,
        account: 'aarav@okaxis',
      );
      expect(validWd.ok, isTrue);
      expect(repo.snapshot.coinBalance, 0);
      expect(repo.snapshot.totalWithdrawnCoins, 500);
    });

    test('AppStateSnapshot serializes and deserializes cleanly', () async {
      final repo = PlayMintRepository(
        storageService: InMemoryStorageService(),
        clock: () => DateTime(2026, 11, 30, 10, 0),
      );
      await repo.initialize();
      await repo.recordGameOutcome(
        gameId: GameId.gemMines,
        score: 90,
        coinsEarned: 90,
        won: true,
      );

      final jsonMap = repo.snapshot.toJson();
      final restored = AppStateSnapshot.fromJson(jsonMap);
      expect(restored.coinBalance, repo.snapshot.coinBalance);
      expect(
        restored.statFor(GameId.gemMines).highScore,
        repo.snapshot.statFor(GameId.gemMines).highScore,
      );
    });
  });
}
