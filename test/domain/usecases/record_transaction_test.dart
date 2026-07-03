import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/usecases/record_transaction.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeTransactionRepository txRepo;
  late RecordTransaction useCase;

  setUp(() {
    txRepo = FakeTransactionRepository();
    useCase = RecordTransaction(txRepo);
  });

  group('RecordTransaction', () {
    test('persists the transaction to the repository', () async {
      final tx = Transaction(
        id: 'tx1',
        accountId: 'acc1',
        categoryId: 'cat1',
        amount: -5000,
        date: DateTime(2026, 1, 15),
        payee: 'Lidl',
      );

      await useCase(tx);

      final saved = await txRepo.findById('tx1');
      expect(saved, equals(tx));
    });

    test('persists an income transaction (positive amount)', () async {
      final tx = Transaction(
        id: 'tx2',
        accountId: 'acc1',
        amount: 300000,
        date: DateTime(2026, 1, 1),
        payee: 'Munkáltató Kft.',
      );

      await useCase(tx);

      final saved = await txRepo.findById('tx2');
      expect(saved!.amount, 300000);
      expect(saved.categoryId, isNull);
    });

    test('persists an uncategorized transaction (null categoryId)', () async {
      final tx = Transaction(
        id: 'tx3',
        accountId: 'acc1',
        amount: -1200,
        date: DateTime(2026, 1, 20),
        payee: 'ATM',
      );

      await useCase(tx);

      final saved = await txRepo.findById('tx3');
      expect(saved!.categoryId, isNull);
    });

    test('multiple transactions are stored independently', () async {
      final tx1 = Transaction(
        id: 'tx1',
        accountId: 'acc1',
        amount: -5000,
        date: DateTime(2026, 1, 10),
        payee: 'Tesco',
      );
      final tx2 = Transaction(
        id: 'tx2',
        accountId: 'acc1',
        amount: -3000,
        date: DateTime(2026, 1, 12),
        payee: 'SPAR',
      );

      await useCase(tx1);
      await useCase(tx2);

      expect(await txRepo.findById('tx1'), equals(tx1));
      expect(await txRepo.findById('tx2'), equals(tx2));
    });
  });
}
