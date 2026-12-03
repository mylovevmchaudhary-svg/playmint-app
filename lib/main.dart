import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/playmint_repository.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/share_service.dart';
import 'ui/core/app_shell.dart';
import 'ui/features/home/home_screen.dart';
import 'ui/features/home/home_view_model.dart';
import 'ui/features/profile/profile_screen.dart';
import 'ui/features/profile/profile_view_model.dart';
import 'ui/features/refer/refer_screen.dart';
import 'ui/features/refer/refer_view_model.dart';
import 'ui/features/task/task_screen.dart';
import 'ui/features/task/task_view_model.dart';
import 'ui/features/wallet/wallet_screen.dart';
import 'ui/features/wallet/wallet_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = PlayMintRepository(
    storageService: SharedPreferencesStorageService(),
  );
  await repository.initialize();

  runApp(
    PlayMintApp(
      repository: repository,
      shareService: const ShareService(),
    ),
  );
}

/// Root PlayMint application wiring dependencies, dark/light themes, and 5-tab navigation.
class PlayMintApp extends StatefulWidget {
  const PlayMintApp({
    super.key,
    required this.repository,
    this.shareService = const ShareService(),
    this.initialTabIndex = 0,
  });

  final PlayMintRepository repository;
  final ShareService shareService;
  final int initialTabIndex;

  @override
  State<PlayMintApp> createState() => _PlayMintAppState();
}

class _PlayMintAppState extends State<PlayMintApp> {
  late int _currentTabIndex;
  late final HomeViewModel _homeVm;
  late final TaskViewModel _taskVm;
  late final ReferViewModel _referVm;
  late final WalletViewModel _walletVm;
  late final ProfileViewModel _profileVm;

  @override
  void initState() {
    super.initState();
    _currentTabIndex = widget.initialTabIndex.clamp(0, 4);
    _homeVm = HomeViewModel(repository: widget.repository);
    _taskVm = TaskViewModel(repository: widget.repository);
    _referVm = ReferViewModel(
      repository: widget.repository,
      shareService: widget.shareService,
    );
    _walletVm = WalletViewModel(repository: widget.repository);
    _profileVm = ProfileViewModel(repository: widget.repository);
  }

  @override
  void dispose() {
    _homeVm.dispose();
    _taskVm.dispose();
    _referVm.dispose();
    _walletVm.dispose();
    _profileVm.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index < 0 || index > 4 || index == _currentTabIndex) return;
    setState(() => _currentTabIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final isDark = widget.repository.snapshot.profile.isDarkMode;
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor:
                isDark ? AppColors.darkSurface : AppColors.lightSurface,
            systemNavigationBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
          ),
        );

        return MaterialApp(
          title: 'PlayMint',
          debugShowCheckedModeBanner: false,
          theme: PlayMintTheme.buildLightTheme(),
          darkTheme: PlayMintTheme.buildDarkTheme(),
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          home: AppShell(
            repository: widget.repository,
            currentIndex: _currentTabIndex,
            onSelectTab: _selectTab,
            pages: <Widget>[
              HomeScreen(
                viewModel: _homeVm,
                repository: widget.repository,
                onGoWallet: () => _selectTab(3),
                onGoTasks: () => _selectTab(1),
              ),
              TaskScreen(
                viewModel: _taskVm,
                onGoHome: () => _selectTab(0),
                onGoRefer: () => _selectTab(2),
                onGoWallet: () => _selectTab(3),
                onGoProfile: () => _selectTab(4),
              ),
              ReferScreen(
                viewModel: _referVm,
                onGoWallet: () => _selectTab(3),
              ),
              WalletScreen(
                viewModel: _walletVm,
                onGoHome: () => _selectTab(0),
              ),
              ProfileScreen(
                viewModel: _profileVm,
                onGoWallet: () => _selectTab(3),
              ),
            ],
          ),
        );
      },
    );
  }
}
