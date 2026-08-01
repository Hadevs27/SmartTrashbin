import 'dart:async';
import 'package:postgres/postgres.dart';
import '../config/database_config.dart';
import 'auth_repository.dart';

class PostgresAuthRepository implements AuthRepository {
  final _authStateController = StreamController<bool>.broadcast();
  bool _isLoggedIn = false;
  Connection? _connection;

  Future<Connection> _getConnection() async {
    if (_connection != null && _connection!.isOpen) {
      return _connection!;
    }
    _connection = await Connection.open(
      Endpoint(
        host: DatabaseConfig.host,
        port: DatabaseConfig.port,
        database: DatabaseConfig.databaseName,
        username: DatabaseConfig.username,
        password: DatabaseConfig.password,
      ),
      settings: const ConnectionSettings(sslMode: SslMode.require),
    );
    return _connection!;
  }

  @override
  Stream<bool> get authStateChanges async* {
    yield _isLoggedIn;
    yield* _authStateController.stream;
  }

  String? _currentUserRole;

  @override
  String? get currentUserRole => _currentUserRole;

  @override
  Future<bool> login(String email, String password) async {
    try {
      final conn = await _getConnection();
      final result = await conn.execute(
        Sql.named('SELECT id, role FROM users WHERE email = @email AND password_hash = @password LIMIT 1'),
        parameters: {'email': email, 'password': password},
      );
      
      if (result.isNotEmpty) {
        _isLoggedIn = true;
        _currentUserRole = result[0][1] as String?;
        _authStateController.add(true);
        return true;
      }
    } catch (e) {
      print('Postgres Login Error: \$e');
    }
    return false;
  }

  @override
  Future<void> logout() async {
    _isLoggedIn = false;
    _currentUserRole = null;
    _authStateController.add(false);
    await _connection?.close();
  }
}
