import 'package:growcrafter_academy/core/state/json_value.dart';

/// Reason recorded for a wallet credit or debit.
enum WalletReason {
  /// Income earned at the end of a scheduled work shift.
  jobPay,

  /// Coins awarded for an optional rewarded advertisement.
  adReward,

  /// Coins purchased through a future in-app purchase integration.
  iap,

  /// Coins spent on virtual shop goods.
  shopPurchase,

  /// A statutory in-game deduction.
  fine,

  /// Coins awarded for a completed achievement.
  achievement,
}

/// Reasons that are permitted to spend coins under the MVP economy rules.
enum SpendReason {
  /// Purchase of virtual equipment, supplies or seeds in the in-game shop.
  shopPurchase,

  /// A statutory in-game deduction.
  fine,
}

/// Direction of a wallet ledger entry.
enum WalletLedgerDirection {
  /// Coins added to the balance.
  credit,

  /// Coins removed from the balance.
  debit,
}

/// Reasons a wallet transaction can be rejected without changing the wallet.
enum WalletTransactionFailure {
  /// Transaction amounts must be positive whole coins.
  invalidAmount,

  /// The requested reason is not permitted for this transaction direction.
  invalidReason,
}

/// Base result for a wallet transaction.
sealed class WalletTransactionResult {
  const WalletTransactionResult();
}

/// A wallet transaction completed and produced an updated wallet.
final class WalletTransactionApplied extends WalletTransactionResult {
  /// Creates a successful transaction result.
  const WalletTransactionApplied({required this.wallet, required this.entry});

  /// Wallet after the transaction.
  final Wallet wallet;

  /// Ledger entry appended by this transaction.
  final WalletLedgerEntry entry;
}

/// A wallet transaction was rejected because its input was not permitted.
final class WalletTransactionRejected extends WalletTransactionResult {
  /// Creates a rejected transaction result.
  const WalletTransactionRejected(this.reason);

  /// Why the requested transaction was rejected.
  final WalletTransactionFailure reason;
}

/// A debit was rejected because the wallet does not contain enough coins.
final class InsufficientFunds extends WalletTransactionResult {
  /// Creates an insufficient-funds result.
  const InsufficientFunds({required this.available, required this.requested});

  /// Number of coins currently available.
  final int available;

  /// Number of coins requested by the debit.
  final int requested;
}

/// Immutable record of one wallet credit or debit.
final class WalletLedgerEntry {
  /// Creates a validated ledger entry.
  factory WalletLedgerEntry({
    required DateTime atUtc,
    required WalletLedgerDirection direction,
    required WalletReason reason,
    required int amount,
    required int balanceAfter,
    Map<String, Object?> additionalFields = const {},
  }) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount');
    }
    if (balanceAfter < 0) {
      throw ArgumentError.value(balanceAfter, 'balanceAfter');
    }
    if (!_isReasonAllowed(direction, reason)) {
      throw ArgumentError.value(reason, 'reason');
    }
    return WalletLedgerEntry._(
      atUtc: atUtc.toUtc(),
      direction: direction,
      reason: reason,
      amount: amount,
      balanceAfter: balanceAfter,
      additionalFields: additionalFields,
    );
  }

  WalletLedgerEntry._({
    required this.atUtc,
    required this.direction,
    required this.reason,
    required this.amount,
    required this.balanceAfter,
    required Map<String, Object?> additionalFields,
  }) : additionalFields = freezeJsonObject(additionalFields);

  /// Restores a ledger entry from persisted JSON.
  factory WalletLedgerEntry.fromJson(Map<String, Object?> json) {
    final rawAtUtc = json['atUtc'];
    final rawAmount = json['amount'];
    final rawBalance = json['balanceAfter'];
    if (rawAtUtc is! String ||
        rawAmount is! int ||
        rawBalance is! int ||
        rawAmount <= 0 ||
        rawBalance < 0) {
      throw const FormatException('Invalid wallet ledger entry fields.');
    }

    late final DateTime atUtc;
    try {
      atUtc = DateTime.parse(rawAtUtc).toUtc();
    } on FormatException {
      throw const FormatException('Invalid wallet ledger timestamp.');
    }

    final direction = _readDirection(json['direction']);
    final reason = _readReason(json['reason']);
    if (!_isReasonAllowed(direction, reason)) {
      throw const FormatException(
        'Invalid wallet ledger reason for direction.',
      );
    }

    return WalletLedgerEntry._(
      atUtc: atUtc,
      direction: direction,
      reason: reason,
      amount: rawAmount,
      balanceAfter: rawBalance,
      additionalFields: jsonAdditionalFields(json, const {
        'atUtc',
        'direction',
        'reason',
        'amount',
        'balanceAfter',
      }),
    );
  }

  /// UTC time at which the transaction was applied.
  final DateTime atUtc;

  /// Whether this entry adds or removes coins.
  final WalletLedgerDirection direction;

  /// Domain reason for the transaction.
  final WalletReason reason;

  /// Positive whole-coin amount moved by the transaction.
  final int amount;

  /// Wallet balance immediately after this transaction.
  final int balanceAfter;

  /// Unrecognized optional fields retained for forward compatibility.
  final Map<String, Object?> additionalFields;

  /// Serializes the entry to fresh JSON-compatible collections.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'atUtc': atUtc.toIso8601String(),
    'direction': direction.name,
    'reason': reason.name,
    'amount': amount,
    'balanceAfter': balanceAfter,
  };
}

/// Immutable wallet balance and append-only transaction history.
final class Wallet {
  /// Creates a wallet with a non-negative balance and consistent ledger.
  new({
    required this.coins,
    List<WalletLedgerEntry> ledger = const [],
    Map<String, Object?> additionalFields = const {},
  }) : ledger = List<WalletLedgerEntry>.unmodifiable(ledger),
       additionalFields = freezeJsonObject(additionalFields) {
    if (coins < 0) {
      throw ArgumentError.value(coins, 'coins');
    }
    if (!_hasConsistentLedger(this.ledger, coins)) {
      throw ArgumentError.value(ledger, 'ledger');
    }
  }

  /// Restores a wallet from its JSON representation.
  factory Wallet.fromJson(Map<String, Object?> json) {
    final rawCoins = json['coins'];
    if (rawCoins is! int || rawCoins < 0) {
      throw const FormatException('Invalid wallet.coins value.');
    }

    final ledger = <WalletLedgerEntry>[];
    if (json.containsKey('ledger')) {
      final rawLedger = json['ledger'];
      if (rawLedger is! List) {
        throw const FormatException('Invalid wallet.ledger value.');
      }
      for (var index = 0; index < rawLedger.length; index++) {
        ledger.add(
          WalletLedgerEntry.fromJson(
            readJsonObject(rawLedger[index], 'wallet.ledger'),
          ),
        );
      }
    }
    if (!_hasConsistentLedger(ledger, rawCoins)) {
      throw const FormatException(
        'Wallet ledger contains an inconsistent balance transition.',
      );
    }

    return Wallet(
      coins: rawCoins,
      ledger: ledger,
      additionalFields: jsonAdditionalFields(json, const {'coins', 'ledger'}),
    );
  }

  /// Current spendable coin balance.
  final int coins;

  /// Ordered, immutable transaction history.
  final List<WalletLedgerEntry> ledger;

  /// Forward-compatible fields not yet modeled by this app version.
  final Map<String, Object?> additionalFields;

  /// Returns a copy with a changed balance, ledger or metadata.
  Wallet copyWith({
    int? coins,
    List<WalletLedgerEntry>? ledger,
    Map<String, Object?>? additionalFields,
  }) => Wallet(
    coins: coins ?? this.coins,
    ledger: ledger ?? this.ledger,
    additionalFields: additionalFields ?? this.additionalFields,
  );

  /// Adds permitted income and records it in the ledger.
  WalletTransactionResult credit({
    required int amount,
    required WalletReason reason,
    required DateTime atUtc,
  }) {
    if (amount <= 0) {
      return const WalletTransactionRejected(
        WalletTransactionFailure.invalidAmount,
      );
    }
    if (!_isReasonAllowed(WalletLedgerDirection.credit, reason)) {
      return const WalletTransactionRejected(
        WalletTransactionFailure.invalidReason,
      );
    }
    return _apply(
      amount: amount,
      direction: WalletLedgerDirection.credit,
      reason: reason,
      atUtc: atUtc,
    );
  }

  /// Spends coins only for virtual shop purchases or statutory deductions.
  ///
  /// Returns [InsufficientFunds] without changing the wallet when the
  /// requested amount exceeds the current balance.
  WalletTransactionResult debit({
    required int amount,
    required SpendReason reason,
    required DateTime atUtc,
  }) {
    if (amount <= 0) {
      return const WalletTransactionRejected(
        WalletTransactionFailure.invalidAmount,
      );
    }
    if (amount > coins) {
      return InsufficientFunds(available: coins, requested: amount);
    }
    final walletReason = switch (reason) {
      SpendReason.shopPurchase => WalletReason.shopPurchase,
      SpendReason.fine => WalletReason.fine,
    };
    return _apply(
      amount: amount,
      direction: WalletLedgerDirection.debit,
      reason: walletReason,
      atUtc: atUtc,
    );
  }

  /// Serializes the wallet while preserving unknown optional metadata.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'coins': coins,
    'ledger': ledger.map((entry) => entry.toJson()).toList(),
  };

  WalletTransactionApplied _apply({
    required int amount,
    required WalletLedgerDirection direction,
    required WalletReason reason,
    required DateTime atUtc,
  }) {
    final nextBalance = direction == WalletLedgerDirection.credit
        ? coins + amount
        : coins - amount;
    final entry = WalletLedgerEntry(
      atUtc: atUtc,
      direction: direction,
      reason: reason,
      amount: amount,
      balanceAfter: nextBalance,
    );
    return WalletTransactionApplied(
      wallet: copyWith(coins: nextBalance, ledger: [...ledger, entry]),
      entry: entry,
    );
  }
}

/// Checks every adjacent ledger transition, not only the final balance.
///
/// The first entry may follow the initial balance (which is intentionally not
/// stored as a transaction). From the second entry onward, each balance must
/// equal the preceding balance plus or minus the recorded amount. Timestamps
/// must remain chronological.
bool _hasConsistentLedger(List<WalletLedgerEntry> ledger, int coins) {
  if (ledger.isEmpty) return true;
  if (ledger.last.balanceAfter != coins) return false;
  for (var index = 1; index < ledger.length; index++) {
    final previous = ledger[index - 1];
    final current = ledger[index];
    if (current.atUtc.isBefore(previous.atUtc)) return false;
    final expectedBalance = current.direction == WalletLedgerDirection.credit
        ? previous.balanceAfter + current.amount
        : previous.balanceAfter - current.amount;
    if (expectedBalance < 0 || current.balanceAfter != expectedBalance) {
      return false;
    }
  }
  return true;
}

bool _isReasonAllowed(WalletLedgerDirection direction, WalletReason reason) =>
    switch (direction) {
      WalletLedgerDirection.credit =>
        reason == WalletReason.jobPay ||
            reason == WalletReason.adReward ||
            reason == WalletReason.iap ||
            reason == WalletReason.achievement,
      WalletLedgerDirection.debit =>
        reason == WalletReason.shopPurchase || reason == WalletReason.fine,
    };

WalletLedgerDirection _readDirection(Object? value) => switch (value) {
  'credit' => WalletLedgerDirection.credit,
  'debit' => WalletLedgerDirection.debit,
  _ => throw const FormatException('Invalid wallet ledger direction.'),
};

WalletReason _readReason(Object? value) => switch (value) {
  'jobPay' => WalletReason.jobPay,
  'adReward' => WalletReason.adReward,
  'iap' => WalletReason.iap,
  'shopPurchase' => WalletReason.shopPurchase,
  'fine' => WalletReason.fine,
  'achievement' => WalletReason.achievement,
  _ => throw const FormatException('Invalid wallet ledger reason.'),
};
