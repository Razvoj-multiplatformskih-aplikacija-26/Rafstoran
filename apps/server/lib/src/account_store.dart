import 'package:domain/domain.dart';
import 'package:postgres/postgres.dart';

const accountDeletedReason = 'Gost je obrisao nalog.';

final class Account {
  const Account({required this.user, required this.passwordHash});

  final User user;
  final String passwordHash;
}

final class AccountStore {
  const AccountStore(this._database);

  final Pool<void> _database;

  Future<Account?> account(String login) => _account('login = @key', login);

  Future<Account?> accountOf(UserId id) => _account('id = @key', id.value);

  Future<User?> user(UserId id) async {
    final rows = await _database.execute(
      Sql.named('SELECT id, name, role FROM users WHERE id = @id AND deleted_at IS NULL'),
      parameters: {'id': id.value},
    );
    if (rows.isEmpty) return null;
    final [userId, name, role] = rows.single;
    return User(id: UserId(userId! as String), name: name! as String, role: Role.values.byName(role! as String));
  }

  Future<void> delete(UserId id, {required DateTime at}) => _database.runTx((transaction) async {
    final user = {'id': id.value};
    await transaction.execute(
      Sql.named("""
        UPDATE reservations
        SET status = 'cancelled', status_by = @id, status_at = @at, cancel_reason = @reason
        WHERE guest_id = @id AND status IN ('pending', 'confirmed') AND starts_at > @at
      """),
      parameters: {...user, 'at': at, 'reason': accountDeletedReason},
    );
    await transaction.execute(Sql.named('UPDATE reservations SET note = NULL WHERE guest_id = @id'), parameters: user);
    await transaction.execute(Sql.named('DELETE FROM idempotency_keys WHERE user_id = @id'), parameters: user);
    await transaction.execute(
      Sql.named('''
        UPDATE users SET name = NULL, login = NULL, password_hash = NULL, deleted_at = @at
        WHERE id = @id AND deleted_at IS NULL
      '''),
      parameters: {...user, 'at': at},
    );
  });

  Future<Account?> _account(String where, String key) async {
    final rows = await _database.execute(
      Sql.named(
        'SELECT id, name, role, password_hash FROM users '
        'WHERE $where AND password_hash IS NOT NULL AND deleted_at IS NULL',
      ),
      parameters: {'key': key},
    );
    if (rows.isEmpty) return null;
    final [id, name, role, hash] = rows.single;
    return Account(
      user: User(id: UserId(id! as String), name: name! as String, role: Role.values.byName(role! as String)),
      passwordHash: hash! as String,
    );
  }
}
