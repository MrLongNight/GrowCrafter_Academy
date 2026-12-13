import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';

void main() {
  final now = DateTime.utc(2026, 12, 13, 5);

  group('Wallet credits', () {
    test('credits every permitted income reason and records the balance', () {
      const reasons = [
        WalletReason.jobPay,
        WalletReason.adReward,
        WalletReason.iap,
        WalletReason.achievement,
      ];

      for (final reason in reasons) {
        final result = Wallet(coins: 500)
            .credit(amount: 25, reason: reason, atUtc: now);

        expect(result, isA<WalletTransactionApplied>());
        final applied = result as WalletTransactionApplied;
        expect(applied.wallet.coins, 525);
        expect(applied.entry.direction, WalletLedgerDirection.credit);
        expect(applied.entry.reason, reason);
        expect(applied.entry.balanceAfter, 525);
        expect(applied.wallet.ledger, [applied.entry]);
      }
    });

    test('rejects spending reasons as income', () {
      for (final reason in [WalletReason.shopPurchase, WalletReason.fine]) {
        final result = Wallet(coins: 500)
            .credit(amount: 10, reason: reason, atUtc: now);

        expect(result, isA<WalletTransactionRejected>());
        expect(
          (result as WalletTransactionRejected).reason,
          WalletTransactionFailure.invalidReason,
        );
      }
    });
  });

  group('Wallet debits', () {
    test('allows only shop purchases and statutory deductions', () {
      expect(SpendReason.values, [SpendReason.shopPurchase, SpendReason.fine]);

      for (final reason in SpendReason.values) {
        final result = Wallet(coins: 50)
            .debit(amount: 20, reason: reason, atUtc: now);

        expect(result, isA<WalletTransactionApplied>());
        final applied = result as WalletTransactionApplied;
        expect(applied.wallet.coins, 30);
        expect(applied.entry.direction, WalletLedgerDirection.debit);
        expect(applied.entry.reason.name, reason.name);
      }
    });

    test('returns InsufficientFunds without making the balance negative', () {
      final wallet = Wallet(coins: 15);
      final result = wallet.debit(
        amount: 16,
        reason: SpendReason.shopPurchase,
        atUtc: now,
      );

      expect(result, isA<InsufficientFunds>());
      final rejected = result as InsufficientFunds;
      expect(rejected.available, 15);
      expect(rejected.requested, 16);
      expect(wallet.coins, 15);
      expect(wallet.ledger, isEmpty);
    });

    test('rejects non-positive credit and debit amounts', () {
      final wallet = Wallet(coins: 100);

      for (final amount in [0, -1]) {
        final credit = wallet.credit(
          amount: amount,
          reason: WalletReason.jobPay,
          atUtc: now,
        );
        final debit = wallet.debit(
          amount: amount,
          reason: SpendReason.shopPurchase,
          atUtc: now,
        );

        expect(credit, isA<WalletTransactionRejected>());
        expect(debit, isA<WalletTransactionRejected>());
        expect(
          (credit as WalletTransactionRejected).reason,
          WalletTransactionFailure.invalidAmount,
        );
        expect(
          (debit as WalletTransactionRejected).reason,
          WalletTransactionFailure.invalidAmount,
        );
      }
    });
  });

  group('Wallet persistence', () {
    test('round-trips the ledger and preserves optional metadata', () {
      final created =
          Wallet(coins: 500, additionalFields: {'future': true}).credit(
            amount: 40,
            reason: WalletReason.jobPay,
            atUtc: now,
          ) as WalletTransactionApplied;
      final restored = Wallet.fromJson(created.wallet.toJson());

      expect(restored.toJson(), created.wallet.toJson());
      expect(restored.coins, 540);
      expect(restored.ledger.single.atUtc, now);
      expect(restored.ledger.single.reason, WalletReason.jobPay);
      expect(restored.additionalFields['future'], isTrue);
    });

    test('accepts a legacy wallet without a ledger', () {
      final restored = Wallet.fromJson({'coins': 125, 'ledgerVersion': 2});

      expect(restored.coins, 125);
      expect(restored.ledger, isEmpty);
      expect(restored.toJson(), {
        'ledgerVersion': 2,
        'coins': 125,
        'ledger': <Object?>[],
      });
    });

    test('rejects malformed entries and inconsistent balances', () {
      expect(
        () => Wallet.fromJson({
          'coins': 100,
          'ledger': [
            {
              'atUtc': now.toIso8601String(),
              'direction': 'debit',
              'reason': 'xp',
              'amount': 10,
              'balanceAfter': 90,
            },
          ],
        }),
        throwsFormatException,
      );
      expect(
        () => Wallet.fromJson({
          'coins': 100,
          'ledger': [
            {
              'atUtc': now.toIso8601String(),
              'direction': 'debit',
              'reason': 'shopPurchase',
              'amount': 10,
              'balanceAfter': 90,
            },
          ],
        }),
        throwsFormatException,
      );
    });

    test('rejects inconsistent intermediate balances and reversed time', () {
      final first = {
        'atUtc': now.toIso8601String(),
        'direction': 'credit',
        'reason': 'jobPay',
        'amount': 20,
        'balanceAfter': 520,
      };
      expect(
        () => Wallet.fromJson({
          'coins': 530,
          'ledger': [
            first,
            {
              'atUtc': now.add(const Duration(minutes: 1)).toIso8601String(),
              'direction': 'credit',
              'reason': 'achievement',
              'amount': 10,
              'balanceAfter': 530,
            },
            {
              'atUtc': now.add(const Duration(minutes: 2)).toIso8601String(),
              'direction': 'debit',
              'reason': 'shopPurchase',
              'amount': 5,
              'balanceAfter': 510,
            },
          ],
        }),
        throwsFormatException,
      );
      expect(
        () => Wallet.fromJson({
          'coins': 530,
          'ledger': [
            first,
            {
              'atUtc': now
                  .subtract(const Duration(minutes: 1))
                  .toIso8601String(),
              'direction': 'credit',
              'reason': 'achievement',
              'amount': 10,
              'balanceAfter': 530,
            },
          ],
        }),
        throwsFormatException,
      );
    });

    test('freezes the ledger and its metadata', () {
      final result = Wallet(coins: 100).credit(
        amount: 5,
        reason: WalletReason.achievement,
        atUtc: now,
      ) as WalletTransactionApplied;

      expect(() => result.wallet.ledger.clear(), throwsUnsupportedError);
      expect(
        () => result.entry.additionalFields['future'] = true,
        throwsUnsupportedError,
      );
    });
  });
}

