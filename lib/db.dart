import 'package:mysql1/mysql1.dart';

class DatabaseHelper {
  final String _dbHost = '172.18.111.42';
  final String _dbUser = '6520310003';
  final String _dbPassword = '6520310003';
  final String _dbName = '6520310003_flutter';

  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  // สร้างการเชื่อมต่อ MySQL
  Future<MySqlConnection> _createConnection() async {
    final settings = ConnectionSettings(
      host: _dbHost,
      port: 3306,
      user: _dbUser,

      password: _dbPassword,
      db: _dbName,
    );
    return await MySqlConnection.connect(settings);
  }

  /// SELECT
  Future<List<Map<String, dynamic>>> query(String sql, [List? values]) async {
    late MySqlConnection conn;
    try {
      conn = await _createConnection();
      final results = await conn.query(sql, values);
      return results.map((row) => row.fields).toList();
    } finally {
      await conn.close();
    }
  }

  /// INSERT / UPDATE / DELETE
  Future<int> execute(String sql, [List? values]) async {
    late MySqlConnection conn;
    try {
      conn = await _createConnection();
      final result = await conn.query(sql, values);
      return result.affectedRows ?? 0;
    } catch (e) {
      print('SQL Error: $e');
      return 0;
    } finally {
      await conn.close();
    }
  }

  /// ✅ เพิ่มเมธอด insert
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final keys = data.keys.toList();
    final values = data.values.toList();
    final placeholders = List.filled(keys.length, '?').join(', ');
    final sql =
        'INSERT INTO $table (${keys.join(', ')}) VALUES ($placeholders)';
    return await execute(sql, values);
  }

  /// ✅ ฟังก์ชันเฉพาะสำหรับบันทึกงาน (SavedJobs)
  Future<int> saveJob(int jobId, int jobSeekerId) async {
    final sql = '''
      INSERT INTO SavedJobs (job_id, job_seeker_id, saved_at) 
      VALUES (?, ?, NOW())
    ''';
    return await execute(sql, [jobId, jobSeekerId]);
  }

  /// ✅ ดึงโปรไฟล์ผู้หางาน (JobSeeker)
  Future<Map<String, dynamic>?> getJobSeekerProfile(int userId) async {
    List<Map<String, dynamic>> result = await query(
      'SELECT * FROM JobSeekers WHERE job_seeker_id = ?',
      [userId],
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  /// ✅ อัปเดตรูปโปรไฟล์ของผู้หางาน
  Future<bool> updateJobSeekerProfilePicture(int userId, String url) async {
    int affected = await execute(
      'UPDATE JobSeekers SET profile_picture=? WHERE job_seeker_id=?',
      [url, userId],
    );
    return affected > 0;
  }

  /// ✅ ดึงโปรไฟล์นายจ้าง (Employer)
  Future<Map<String, dynamic>?> getEmployerProfile(int employerId) async {
    List<Map<String, dynamic>> result = await query(
      'SELECT * FROM Employers WHERE employer_id = ?',
      [employerId],
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  /// ✅ อัปเดตโลโก้บริษัท (Employer)
  Future<bool> updateEmployerLogo(int employerId, String logoUrl) async {
    int affected = await execute(
      'UPDATE Employers SET company_logo_url=? WHERE employer_id=?',
      [logoUrl, employerId],
    );
    return affected > 0;
  }

  /// ✅ อัปเดตข้อมูลบริษัททั่วไป
  Future<bool> updateEmployerInfo(
    int employerId,
    Map<String, dynamic> data,
  ) async {
    if (data.isEmpty) return false;
    final setClause = data.keys.map((key) => '$key=?').join(', ');
    final values = [...data.values, employerId];
    int affected = await execute(
      'UPDATE Employers SET $setClause WHERE employer_id=?',
      values,
    );
    return affected > 0;
  }
}
