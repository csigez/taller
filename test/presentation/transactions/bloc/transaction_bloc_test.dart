import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/entities/year_month.dart';
import 'package:taller/presentation/transactions/bloc/transaction_bloc.dart';

import '../../../helpers/fake_repositories.dart';

void main() {
  late FakeTransactionRepository repository;

  const jan = YearMonth(2026, 1);

  final groceryTx = Transaction(
    id: 'tx-groceries',
    accountId: 'acc-cash',
    categoryId: 'cat-groceries',
    amount: -12000,
    date: DateTime(2026, 1, 3),
    payee: 'Lidl',
  );
  final rentTx = Transaction(
    id: 'tx-rent',
    accountId: 'acc-checking',
    categoryId: 'cat-rent',
    amount: -150000,
    date: DateTime(2026, 1, 5),
    payee: 'Bérbeadó',
  );

  setUp(() {
    repository = FakeTransactionRepository();
  });

  group('TransactionBloc', () {
    blocTest<TransactionBloc, TransactionState>(
      'TransactionsRequested with no filter loads every transaction',
      build: () => TransactionBloc(repository),
      setUp: () async {
        await repository.save(groceryTx);
        await repository.save(rentTx);
      },
      act: (bloc) => bloc.add(const TransactionsRequested()),
      expect: () => [
        const TransactionLoading(),
        TransactionLoaded(
          transactions: [groceryTx, rentTx],
          filter: const AllTransactionsFilter(),
        ),
      ],
    );

    blocTest<TransactionBloc, TransactionState>(
      'TransactionsRequested with an account filter only returns that account\'s transactions',
      build: () => TransactionBloc(repository),
      setUp: () async {
        await repository.save(groceryTx);
        await repository.save(rentTx);
      },
      act: (bloc) =>
          bloc.add(const TransactionsRequested(AccountTransactionsFilter('acc-cash'))),
      expect: () => [
        const TransactionLoading(),
        TransactionLoaded(
          transactions: [groceryTx],
          filter: const AccountTransactionsFilter('acc-cash'),
        ),
      ],
    );

    blocTest<TransactionBloc, TransactionState>(
      'TransactionsRequested with a category filter delegates to findByCategory',
      build: () => TransactionBloc(repository),
      setUp: () async {
        await repository.save(groceryTx);
        await repository.save(rentTx);
      },
      act: (bloc) => bloc.add(
        const TransactionsRequested(
          CategoryTransactionsFilter(categoryId: 'cat-rent', month: jan),
        ),
      ),
      expect: () => [
        const TransactionLoading(),
        TransactionLoaded(
          transactions: [rentTx],
          filter: const CategoryTransactionsFilter(categoryId: 'cat-rent', month: jan),
        ),
      ],
    );

    blocTest<TransactionBloc, TransactionState>(
      'TransactionCreated saves the transaction and reloads using the active filter',
      build: () => TransactionBloc(repository),
      act: (bloc) => bloc
        ..add(const TransactionsRequested(AccountTransactionsFilter('acc-cash')))
        ..add(TransactionCreated(groceryTx)),
      expect: () => [
        const TransactionLoading(),
        const TransactionLoaded(
          transactions: [],
          filter: AccountTransactionsFilter('acc-cash'),
        ),
        const TransactionLoading(),
        TransactionLoaded(
          transactions: [groceryTx],
          filter: const AccountTransactionsFilter('acc-cash'),
        ),
      ],
    );

    blocTest<TransactionBloc, TransactionState>(
      'TransactionUpdated saves the edited transaction and reloads',
      build: () => TransactionBloc(repository),
      setUp: () async => repository.save(groceryTx),
      act: (bloc) => bloc.add(
        TransactionUpdated(
          Transaction(
            id: 'tx-groceries',
            accountId: 'acc-cash',
            categoryId: 'cat-groceries',
            amount: -13500,
            date: DateTime(2026, 1, 3),
            payee: 'Lidl',
          ),
        ),
      ),
      expect: () => [
        const TransactionLoading(),
        TransactionLoaded(
          transactions: [
            Transaction(
              id: 'tx-groceries',
              accountId: 'acc-cash',
              categoryId: 'cat-groceries',
              amount: -13500,
              date: DateTime(2026, 1, 3),
              payee: 'Lidl',
            ),
          ],
          filter: const AllTransactionsFilter(),
        ),
      ],
    );

    blocTest<TransactionBloc, TransactionState>(
      'TransactionDeleted removes the transaction and reloads using the active filter',
      build: () => TransactionBloc(repository),
      setUp: () async {
        await repository.save(groceryTx);
        await repository.save(rentTx);
      },
      act: (bloc) => bloc
        ..add(const TransactionsRequested())
        ..add(const TransactionDeleted('tx-rent')),
      expect: () => [
        const TransactionLoading(),
        TransactionLoaded(
          transactions: [groceryTx, rentTx],
          filter: const AllTransactionsFilter(),
        ),
        const TransactionLoading(),
        TransactionLoaded(
          transactions: [groceryTx],
          filter: const AllTransactionsFilter(),
        ),
      ],
    );

    blocTest<TransactionBloc, TransactionState>(
      'emits an error state when the repository fails to load',
      build: () {
        repository.errorToThrow = Exception('db unavailable');
        return TransactionBloc(repository);
      },
      act: (bloc) => bloc.add(const TransactionsRequested()),
      expect: () => [
        const TransactionLoading(),
        const TransactionError('Exception: db unavailable'),
      ],
    );

    blocTest<TransactionBloc, TransactionState>(
      'emits an error state when saving a new transaction fails',
      build: () {
        repository.errorToThrow = Exception('constraint violation');
        return TransactionBloc(repository);
      },
      act: (bloc) => bloc.add(TransactionCreated(groceryTx)),
      expect: () => [const TransactionError('Exception: constraint violation')],
    );
  });
}
