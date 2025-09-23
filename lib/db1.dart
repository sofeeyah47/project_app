// db.dart
import 'package:mysql1/mysql1.dart';

// Note: You must add the mysql1 dependency to your pubspec.yaml file:
// dependencies:
//   flutter:
//     sdk: flutter
//   mysql1: ^0.19.2

/// !! WARNING: This class is for demonstration purposes only.
/// !! DO NOT USE THIS IN A PRODUCTION APP.
/// !! It exposes your database credentials to the public.
/// !! The correct approach is to use a backend API.
class DatabaseHelper {
  // Simulating reading from a `.env` file.
  // In a real scenario, these values would be hardcoded in the app,
  // which is why this approach is insecure.
  final String _dbHost = '172.18.111.42';
  final String _dbUser = '6520310003';
  final String _dbPassword = '6520310003';
  final String _dbName = '6520310003_flutter';

  // Use a singleton pattern to manage the database connection
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  MySqlConnection? _conn;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  /// Establishes a connection to the MySQL database.
  Future<MySqlConnection> connect() async {
    if (_conn != null) {
      // Return the existing connection if it's already open
      return _conn!;
    }

    try {
      final settings = ConnectionSettings(
        host: _dbHost,
        port: 3306, // Default MySQL port
        user: _dbUser,
        password: _dbPassword,
        db: _dbName,
      );
      _conn = await MySqlConnection.connect(settings);
      print('Successfully connected to the MySQL database.');
      return _conn!;
    } catch (e) {
      print('Error connecting to the database: $e');
      rethrow;
    }
  }

  /// Closes the database connection.
  Future<void> close() async {
    if (_conn != null) {
      await _conn!.close();
      _conn = null;
      print('Database connection closed.');
    }
  }

  /// Executes a simple query to fetch data.
  Future<List<Map<String, dynamic>>?> query(String sql, [List? values]) async {
    try {
      final conn = await connect();
      final results = await conn.query(sql, values);

      // Convert results to a more usable format (list of maps)
      final List<Map<String, dynamic>> data = [];
      for (var row in results) {
        data.add(row.fields);
      }
      return data;
    } catch (e) {
      print('Error executing query: $e');
      return null;
    }
  }
}
