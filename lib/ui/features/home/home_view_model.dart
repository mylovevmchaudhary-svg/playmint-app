import 'package:flutter/foundation.dart';

import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/app_state_snapshot.dart';
import '../../../domain/models/game_info.dart';

/// ViewModel managing the Home screen dashboard, search, and game catalog filters.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required PlayMintRepository repository})
      : _repository = repository {
    _repository.addListener(_onRepoChanged);
  }

  final PlayMintRepository _repository;

  GameCategory? _selectedCategory;
  String _searchQuery = '';

  GameCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  AppStateSnapshot get snapshot => _repository.snapshot;

  List<GameInfo> get filteredGames {
    final query = _searchQuery.trim().toLowerCase();
    return GameCatalog.all.where((game) {
      final matchesCategory =
          _selectedCategory == null || game.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          game.title.toLowerCase().contains(query) ||
          game.subtitle.toLowerCase().contains(query) ||
          game.category.label.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void selectCategory(GameCategory? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void updateSearch(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void _onRepoChanged() => notifyListeners();

  @override
  void dispose() {
    _repository.removeListener(_onRepoChanged);
    super.dispose();
  }
}
