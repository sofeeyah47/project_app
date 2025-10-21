// // db.dart
// import 'package:mysql1/mysql1.dart';

// class DatabaseHelper {
//   final String _dbHost = '172.18.111.42';
//   final String _dbUser = '6520310003';
//   final String _dbPassword = '6520310003';
//   final String _dbName = '6520310003_flutter';

//   // Singleton
//   static final DatabaseHelper _instance = DatabaseHelper._internal();
//   factory DatabaseHelper() => _instance;
//   DatabaseHelper._internal();

//   // สร้างการเชื่อมต่อใหม่ทุกครั้ง
//   Future<MySqlConnection> _createConnection() async {
//     final settings = ConnectionSettings(
//       host: _dbHost,
//       port: 3306,
//       user: _dbUser,
//       password: _dbPassword,
//       db: _dbName,
//     );
//     return await MySqlConnection.connect(settings);
//   }

//   /// SELECT — คืนค่า List<Map>
//   Future<List<Map<String, dynamic>>> query(String sql, [List? values]) async {
//     late MySqlConnection conn;
//     try {
//       conn = await _createConnection();
//       final results = await conn.query(sql, values);
//       return results.map((row) => row.fields).toList();
//     } finally {
//       await conn.close(); // ปิดเสมอ แม้จะ error
//       print('🔌 [QUERY] MySQL connection closed.');
//     }
//   }

//   /// INSERT / UPDATE / DELETE — คืนค่า affectedRows
//   Future<int> execute(String sql, [List? values]) async {
//     late MySqlConnection conn;
//     try {
//       conn = await _createConnection();
//       final result = await conn.query(sql, values);
//       return result.affectedRows ?? 0;
//     } catch (e) {
//       print('❌ SQL Error: $e');
//       return 0;
//     } finally {
//       await conn.close(); // ปิดเสมอ
//       print('🔌 [EXECUTE] MySQL connection closed.');
//     }
//   }
// }
