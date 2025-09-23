// db.dart
import 'package:mysql1/mysql1.dart';

class DatabaseHelper {
  final String _dbHost = '172.18.111.42';
  final String _dbUser = '6520310003';
  final String _dbPassword = '6520310003';
  final String _dbName = '6520310003_flutter';

  static final DatabaseHelper _instance = DatabaseHelper._internal();
  MySqlConnection? _conn;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<MySqlConnection> connect() async {
    if (_conn != null) return _conn!;

    final settings = ConnectionSettings(
      host: _dbHost,
      port: 3306,
      user: _dbUser,
      password: _dbPassword,
      db: _dbName,
    );
    _conn = await MySqlConnection.connect(settings);
    print('Connected to MySQL database.');
    return _conn!;
  }

  Future<void> close() async {
    if (_conn != null) {
      await _conn!.close();
      _conn = null;
      print('Database connection closed.');
    }
  }

  /// SELECT
  Future<List<Map<String, dynamic>>> query(String sql, [List? values]) async {
    final conn = await connect();
    final results = await conn.query(sql, values);
    return results.map((row) => row.fields).toList();
  }

  /// INSERT / UPDATE / DELETE
  Future<int> execute(String sql, [List? values]) async {
    try {
      final conn = await connect();
      final result = await conn.query(sql, values);
      return result.affectedRows ?? 0;
    } catch (e) {
      print('Error executing SQL: $e');
      return 0;
    }
  }
}
