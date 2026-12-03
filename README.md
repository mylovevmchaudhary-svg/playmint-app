# PlayMint — Mobile Play-to-Earn Arcade (Flutter)

**PlayMint** ek complete mobile gaming & rewards Flutter application hai jisme **5 main pages** aur **7 real playable mini-games** shamil hain.

## 5 Pages (Bottom Navigation / Adaptive Rail)
1. **Home** — Daily goal progress, game search & genre filter (`Arcade`, `Luck`, `Puzzle`, `Strategy`), aur 7 playable games launcher.
2. **Task** — 7-Day Daily Check-In Streak calendar, auto-tracked Daily Missions, aur Lifetime Milestone bonuses.
3. **Refer** — Unique referral code (`MINT4829`), Copy + native Android Share Sheet (`MethodChannel`), friend invite code redemption, referral tier chests, aur invited friends tracker.
4. **Wallet** — Live Coin balance + INR conversion (`10 Coins = ₹1.00`), UPI / Bank / Gift Voucher withdrawal request sheet, aur filterable Transaction Ledger.
5. **Profile** — Player Rank tiers (`Bronze` → `Diamond`), personal high scores across all 7 games, avatar & UPI profile editor, Dark/Light theme toggle, aur Haptics/Reminders settings.

## 7 Playable Earning Mini-Games
1. **Spin & Win** (`lib/ui/features/games/spin_win_game.dart`) — 8-slice physics-eased neon prize wheel (10–250 Coins).
2. **Scratch Gold** (`lib/ui/features/games/scratch_card_game.dart`) — Finger-drag metallic foil scratch card (20–150 Coins).
3. **Sky Catcher** (`lib/ui/features/games/sky_catcher_game.dart`) — 60fps arcade coin/gem catcher with drag controls & bomb dodging (15–180 Coins).
4. **Tap Blitz** (`lib/ui/features/games/tap_blitz_game.dart`) — 25s 4×4 reflex tap arena with up to 4× combo multiplier (10–140 Coins).
5. **Gem Mines** (`lib/ui/features/games/gem_mines_game.dart`) — 5×5 strategy minesweeper pot multiplier with instant Cash Out (18–300 Coins).
6. **Mind Match** (`lib/ui/features/games/mind_match_game.dart`) — 3D animated card-flip memory puzzle (40–120 Coins).
7. **Math Blitz** (`lib/ui/features/games/math_blitz_game.dart`) — 30s rapid arithmetic streak challenge (10–150 Coins).

## Project Structure (MVVM + Repository Architecture)
- `lib/core/` — Reward constants, Dark/Light Material 3 themes, coin/INR/date formatters
- `lib/domain/models/` — `GameInfo`, `TaskItem`, `WalletTransaction`, `ReferralFriend`, `UserProfile`, `AppStateSnapshot`
- `lib/data/` — `StorageService` (`SharedPreferences`), `ShareService` (Android `MethodChannel`), `SeedFactory`, `PlayMintRepository`
- `lib/ui/` — Responsive `AppShell`, ViewModels, 5 screens, and 7 mini-game screens
- `test/` — Repository unit tests & end-to-end widget tests
- `android/` — Android Manifest, `MainActivity.kt` (native share bridge), launch theme

## Running & Building APK
- Local Flutter SDK installed ho to:
  ```bash
  flutter pub get
  flutter analyze --no-fatal-infos --fatal-warnings
  flutter test
  flutter run
  ```
- Bina local Flutter SDK ke Android APK banane ke liye `build_apk_github.bat` run karein (ya GitHub repo par push karein) — `.github/workflows/build_apk.yml` automatically `flutter analyze`, `flutter test`, aur release APK (`PlayMint_App.apk`) build karke **Releases** tab mein publish karega.

> **Important Note on Payouts**: In this standalone offline build, coins, tasks, referrals, and withdrawal requests are persisted locally on the device via `SharedPreferences`. Before launching real-money payouts in production, connect `PlayMintRepository` to your verified server-side wallet & payment gateway APIs.
