import '../entities/account.dart';

abstract class AccountRepository {
  Future<void> save(Account account);
  Future<Account?> findById(String id);
  Future<List<Account>> findAll();
  Future<void> delete(String id);
}
