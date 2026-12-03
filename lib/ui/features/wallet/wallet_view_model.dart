import 'package:flutter/foundation.dart';

import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/app_state_snapshot.dart';
import '../../../domain/models/wallet_transaction.dart';

/// ViewModel managing Wallet balance, payout withdrawals, and ledger filters.
class WalletViewModel extends ChangeNotifier {
  WalletViewModel({required PlayMintRepository repository})
      : _repository = repository {
    _repository.addListener(_onRepoChanged);
  }

  final PlayMintRepository _repository;

  TransactionType? _selectedType;
  TransactionType? get selectedType => _selectedType;

  AppStateSnapshot get snapshot => _repository.snapshot;

  List<WalletTransaction> get filteredTransactions {
    if (_selectedType == null) return snapshot.transactions;
    return snapshot.transactions
        .where((tx) => tx.type == _selectedType)
        .toList();
  }

  void selectFilter(TransactionType? type) {
    if (_selectedType == type) return;
    _selectedType = type;
    notifyListeners();
  }

  Future<ActionResult<WalletTransaction>> requestWithdrawal({
    required int coinsAmount,
    required PayoutMethod method,
    required String account,
  }) {
    return _repository.requestWithdrawal(
      coinsAmount: coinsAmount,
      method: method,
      account: account,
    );
  }

  void _onRepoChanged() => notifyListeners();

  @override
  void dispose() {
    _repository.removeListener(_onRepoChanged);
    super.dispose();
  }
}
