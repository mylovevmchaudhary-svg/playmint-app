import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/wallet_transaction.dart';
import '../../core/widgets/coin_badge.dart';
import 'wallet_view_model.dart';

/// Page 4: Coin balance, INR conversion, withdrawal requests, and transaction ledger.
class WalletScreen extends StatelessWidget {
  const WalletScreen({
    super.key,
    required this.viewModel,
    required this.onGoHome,
  });

  final WalletViewModel viewModel;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final snapshot = viewModel.snapshot;
        final haptics = snapshot.profile.hapticsEnabled;
        final transactions = viewModel.filteredTransactions;
        final theme = Theme.of(context);
        final pm = context.pm;

        return SafeArea(
          child: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'My Wallet',
                            style: theme.textTheme.headlineMedium,
                          ),
                        ),
                        Semantics(
                          label:
                              'Conversion rate: ${AppConstants.coinsPerInr} coins equals 1 rupee',
                          child: ExcludeSemantics(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: pm.elevated,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: pm.stroke),
                              ),
                              child: Text(
                                '${AppConstants.coinsPerInr} 🪙 = ₹1.00',
                                style: theme.textTheme.labelMedium,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Available Balance',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.end,
                            spacing: 10,
                            runSpacing: 4,
                            children: <Widget>[
                              Semantics(
                                label:
                                    '${Formatters.coins(snapshot.coinBalance)} coins',
                                child: ExcludeSemantics(
                                  child: Text(
                                    '${Formatters.coins(snapshot.coinBalance)} 🪙',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.6,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '≈ ${Formatters.inrFromCoins(snapshot.coinBalance)}',
                                  style: const TextStyle(
                                    color: Color(0xFFFFE58F),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: <Widget>[
                              _WalletStatPill(
                                label: 'Earned',
                                value: Formatters.coins(
                                  snapshot.lifetimeEarnedCoins,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _WalletStatPill(
                                label: 'Withdrawn',
                                value: Formatters.coins(
                                  snapshot.totalWithdrawnCoins,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _WalletStatPill(
                                label: 'Pending',
                                value: Formatters.coins(
                                  snapshot.pendingWithdrawalCoins,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () {
                                    Haptics.medium(haptics);
                                    _openWithdrawSheet(context);
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF0A2540),
                                  ),
                                  icon: const Icon(Icons.outbox_rounded),
                                  label: const Text('Withdraw'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: onGoHome,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor:
                                        Colors.black.withValues(alpha: 0.25),
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(color: Colors.white70),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  icon: const Icon(Icons.sports_esports_rounded),
                                  label: const Text('Earn More'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    MintSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.info_outline_rounded,
                            color: pm.skyText,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Min withdrawal: ${AppConstants.minWithdrawalCoins} Coins (${Formatters.inrFromCoins(AppConstants.minWithdrawalCoins)}). Payouts support UPI, Bank & Vouchers.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const SectionHeader(
                      title: 'Transaction History',
                      subtitle: 'Every game reward, bonus & payout',
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          _FilterChip(
                            label: 'All',
                            selected: viewModel.selectedType == null,
                            onTap: () => viewModel.selectFilter(null),
                          ),
                          ...TransactionType.values.map(
                            (type) => _FilterChip(
                              label: type.label,
                              selected: viewModel.selectedType == type,
                              onTap: () => viewModel.selectFilter(type),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (transactions.isEmpty)
                      MintSurfaceCard(
                        child: Column(
                          children: <Widget>[
                            Icon(
                              Icons.receipt_long_rounded,
                              size: 38,
                              color: pm.textMuted,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No transactions in this filter',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      )
                    else
                      ...transactions.map(
                        (tx) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _TransactionRow(tx: tx),
                        ),
                      ),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openWithdrawSheet(BuildContext context) async {
    final snapshot = viewModel.snapshot;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _WithdrawModalSheet(
        viewModel: viewModel,
        initialUpi: snapshot.profile.upiId,
        availableCoins: snapshot.coinBalance,
        hapticsEnabled: snapshot.profile.hapticsEnabled,
      ),
    );
  }
}

class _WalletStatPill extends StatelessWidget {
  const _WalletStatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MergeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pm = context.pm;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
        backgroundColor: pm.surface,
        side: BorderSide(
          color: selected ? theme.colorScheme.primary : pm.stroke,
        ),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.tx});

  final WalletTransaction tx;

  IconData _iconFor(TransactionType type) {
    switch (type) {
      case TransactionType.gameWin:
        return Icons.sports_esports_rounded;
      case TransactionType.taskReward:
        return Icons.task_alt_rounded;
      case TransactionType.referralBonus:
        return Icons.card_giftcard_rounded;
      case TransactionType.checkInBonus:
        return Icons.local_fire_department_rounded;
      case TransactionType.withdrawal:
        return Icons.outbox_rounded;
    }
  }

  Color _colorFor(TransactionType type, PlayMintPalette pm) {
    switch (type) {
      case TransactionType.gameWin:
        return pm.mintText;
      case TransactionType.taskReward:
        return pm.skyText;
      case TransactionType.referralBonus:
        return pm.violetText;
      case TransactionType.checkInBonus:
        return pm.goldText;
      case TransactionType.withdrawal:
        return pm.dangerText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;
    final color = _colorFor(tx.type, pm);
    final theme = Theme.of(context);
    final isPositive = tx.isCredit;
    final amountSign = isPositive ? 'Earned' : 'Withdrawn';

    return Semantics(
      label:
          '${tx.title}, $amountSign ${Formatters.coins(tx.amountCoins.abs())} coins, ${tx.status.label}',
      child: ExcludeSemantics(
        child: MintSurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(_iconFor(tx.type), color: color, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      tx.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${tx.subtitle} • ${Formatters.relativeTime(tx.createdAt)}',
                      style: theme.textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '${isPositive ? '+' : ''}${Formatters.coins(tx.amountCoins)} 🪙',
                    style: TextStyle(
                      color: isPositive ? pm.mintText : pm.dangerText,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tx.status.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: tx.status == TransactionStatus.processing
                          ? pm.goldText
                          : pm.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WithdrawModalSheet extends StatefulWidget {
  const _WithdrawModalSheet({
    required this.viewModel,
    required this.initialUpi,
    required this.availableCoins,
    required this.hapticsEnabled,
  });

  final WalletViewModel viewModel;
  final String initialUpi;
  final int availableCoins;
  final bool hapticsEnabled;

  @override
  State<_WithdrawModalSheet> createState() => _WithdrawModalSheetState();
}

class _WithdrawModalSheetState extends State<_WithdrawModalSheet> {
  PayoutMethod _method = PayoutMethod.upi;
  late final TextEditingController _amountController;
  late final TextEditingController _accountController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    const defaultCoins = AppConstants.minWithdrawalCoins;
    _amountController = TextEditingController(text: '$defaultCoins');
    _accountController = TextEditingController(text: widget.initialUpi);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pm = context.pm;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final parsedCoins = int.tryParse(_amountController.text.trim()) ?? 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Withdraw Earnings',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text(
              'Available: ${Formatters.coins(widget.availableCoins)} coins (${Formatters.inrFromCoins(widget.availableCoins)})',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text('Payout Method', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PayoutMethod.values.map((m) {
                return ChoiceChip(
                  label: Text(m.label),
                  selected: _method == m,
                  onSelected: (_) => setState(() {
                    _method = m;
                    _errorText = null;
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() => _errorText = null),
              decoration: InputDecoration(
                labelText: 'Coins to Withdraw',
                hintText: 'Min ${AppConstants.minWithdrawalCoins} Coins',
                suffixText: Formatters.inrFromCoins(parsedCoins),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: <int>[500, 1000, 2500].map((preset) {
                return ActionChip(
                  label: Text('$preset coins'),
                  onPressed: () {
                    setState(() {
                      _amountController.text = '$preset';
                      _errorText = null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _accountController,
              onChanged: (_) => setState(() => _errorText = null),
              decoration: InputDecoration(
                labelText: 'Destination Account',
                hintText: _method.accountHint,
              ),
            ),
            if (_errorText != null) ...<Widget>[
              const SizedBox(height: 10),
              Semantics(
                liveRegion: true,
                child: Text(
                  _errorText!,
                  style: TextStyle(
                    color: pm.dangerText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  Haptics.medium(widget.hapticsEnabled);
                  final amount = int.tryParse(_amountController.text.trim()) ?? 0;
                  final result = await widget.viewModel.requestWithdrawal(
                    coinsAmount: amount,
                    method: _method,
                    account: _accountController.text,
                  );
                  if (!context.mounted) return;
                  if (result.ok) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(result.message)),
                    );
                  } else {
                    setState(() => _errorText = result.message);
                  }
                },
                child: Text(
                  'Submit Withdrawal (${Formatters.inrFromCoins(parsedCoins)})',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
