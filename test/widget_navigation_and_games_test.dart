import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playmint_app/data/repositories/playmint_repository.dart';
import 'package:playmint_app/data/services/local_storage_service.dart';
import 'package:playmint_app/domain/models/game_info.dart';
import 'package:playmint_app/main.dart';

void main() {
  Future<PlayMintRepository> buildTestRepository() async {
    final repo = PlayMintRepository(
      storageService: InMemoryStorageService(),
      clock: () => DateTime(2026, 11, 30, 12, 0),
    );
    await repo.initialize();
    return repo;
  }

  testWidgets('renders all 5 tabs and all 7 games on Home', (tester) async {
    final repo = await buildTestRepository();
    await tester.pumpWidget(PlayMintApp(repository: repo));
    await tester.pumpAndSettle();

    // Verify 5 navigation destinations: Home, Task, Refer, Wallet, Profile.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Task'), findsOneWidget);
    expect(find.text('Refer'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Verify all 7 games exist in Home list.
    for (final game in GameCatalog.all) {
      await tester.scrollUntilVisible(
        find.text(game.title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(game.title), findsOneWidget);
    }
  });

  testWidgets('navigates across all 5 tabs and claims daily check-in', (tester) async {
    final repo = await buildTestRepository();
    await tester.pumpWidget(PlayMintApp(repository: repo));
    await tester.pumpAndSettle();

    // Go to Task tab and claim Day 1 streak bonus.
    await tester.tap(find.text('Task'));
    await tester.pumpAndSettle();
    expect(find.text('7-Day Check-In Streak'), findsOneWidget);

    final claimBtn = find.textContaining('Claim Day 1 Bonus');
    await tester.ensureVisible(claimBtn);
    await tester.tap(claimBtn);
    await tester.pumpAndSettle();
    expect(repo.snapshot.coinBalance, 170);

    // Go to Refer tab and apply a referral code.
    await tester.tap(find.text('Refer'));
    await tester.pumpAndSettle();
    final codeField = find.byType(TextField).last;
    await tester.ensureVisible(codeField);
    await tester.enterText(codeField, 'WELCOME50');
    final applyBtn = find.text('Apply');
    await tester.ensureVisible(applyBtn);
    await tester.tap(applyBtn);
    await tester.pumpAndSettle();
    expect(repo.snapshot.coinBalance, 270);

    // Go to Wallet tab.
    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Available Balance'), findsOneWidget);

    // Go to Profile tab.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('7-Game High Scores'), findsOneWidget);
  });

  testWidgets('launches Scratch Gold and credits wallet coins', (tester) async {
    final repo = await buildTestRepository();
    await tester.pumpWidget(PlayMintApp(repository: repo));
    await tester.pumpAndSettle();

    final startCoins = repo.snapshot.coinBalance;
    await tester.scrollUntilVisible(
      find.text('Scratch Gold'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Scratch Gold'));
    await tester.pumpAndSettle();

    final revealBtn = find.text('Quick Reveal Card');
    expect(revealBtn, findsOneWidget);
    await tester.ensureVisible(revealBtn);
    await tester.tap(revealBtn);
    await tester.pumpAndSettle();

    expect(find.text('Awesome Match!'), findsOneWidget);
    expect(repo.snapshot.coinBalance, greaterThan(startCoins));
  });
}
