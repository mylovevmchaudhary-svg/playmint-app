/// Ledger transaction category.
enum TransactionType {
  gameWin('game_win', 'Game Win'),
  taskReward('task_reward', 'Task Claim'),
  referralBonus('referral_bonus', 'Referral'),
  checkInBonus('check_in', 'Daily Streak'),
  withdrawal('withdrawal', 'Withdrawal');

  const TransactionType(this.key, this.label);
  final String key;
  final String label;

  static TransactionType fromKey(String key) {
    return TransactionType.values.firstWhere(
      (e) => e.key == key,
      orElse: () => TransactionType.gameWin,
    );
  }
}

/// Settlement status of a ledger item.
enum TransactionStatus {
  completed('completed', 'Completed'),
  processing('processing', 'Processing'),
  failed('failed', 'Failed');

  const TransactionStatus(this.key, this.label);
  final String key;
  final String label;

  static TransactionStatus fromKey(String key) {
    return TransactionStatus.values.firstWhere(
      (e) => e.key == key,
      orElse: () => TransactionStatus.completed,
    );
  }
}

/// Supported payout channels in the Wallet withdrawal sheet.
enum PayoutMethod {
  upi('upi', 'UPI Instant', 'Enter UPI ID (e.g. name@okaxis)'),
  bankTransfer('bank', 'Bank Transfer', 'Account No / IFSC (e.g. HDFC ••4821)'),
  giftVoucher('voucher', 'Gift Voucher', 'Delivery Email (e.g. player@mail.com)');

  const PayoutMethod(this.key, this.label, this.accountHint);
  final String key;
  final String label;
  final String accountHint;

  static PayoutMethod? fromKey(String? key) {
    if (key == null || key.isEmpty) return null;
    for (final value in PayoutMethod.values) {
      if (value.key == key) return value;
    }
    return null;
  }
}

/// Immutable ledger entry for earned coins and withdrawals.
class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amountCoins,
    required this.type,
    required this.status,
    required this.createdAt,
    this.payoutMethod,
    this.destinationAccount,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Positive for credits, negative for withdrawals.
  final int amountCoins;
  final TransactionType type;
  final TransactionStatus status;
  final DateTime createdAt;
  final PayoutMethod? payoutMethod;
  final String? destinationAccount;

  bool get isCredit => amountCoins >= 0;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'amountCoins': amountCoins,
        'type': type.key,
        'status': status.key,
        'createdAt': createdAt.toIso8601String(),
        'payoutMethod': payoutMethod?.key,
        'destinationAccount': destinationAccount,
      };

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      subtitle: (json['subtitle'] as String?) ?? '',
      amountCoins: (json['amountCoins'] as num?)?.toInt() ?? 0,
      type: TransactionType.fromKey((json['type'] as String?) ?? 'game_win'),
      status: TransactionStatus.fromKey(
        (json['status'] as String?) ?? 'completed',
      ),
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      payoutMethod: PayoutMethod.fromKey(json['payoutMethod'] as String?),
      destinationAccount: json['destinationAccount'] as String?,
    );
  }
}
