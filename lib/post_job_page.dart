import 'package:flutter/material.dart';
import 'db.dart';

class PostJobPage extends StatefulWidget {
  final int employerId;
  const PostJobPage({super.key, required this.employerId});

  @override
  State<PostJobPage> createState() => _PostJobPageState();
}

class _PostJobPageState extends State<PostJobPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _qualificationsController =
      TextEditingController();
  final TextEditingController _positionController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _jobTypeController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _companyController.dispose();
    _qualificationsController.dispose();
    _positionController.dispose();
    _salaryController.dispose();
    _locationController.dispose();
    _jobTypeController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _postJob() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final dbHelper = DatabaseHelper();
    final sql = """
      INSERT INTO Jobs (
        employer_id, title, description, requirements,
        location, salary_range, job_type, is_open, created_at, updated_at, image_url
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW(), ?)
    """;

    final rowsAffected = await dbHelper.execute(sql, [
      widget.employerId,
      _positionController.text,
      _companyController.text, // ใช้เป็น description คร่าวๆ
      _qualificationsController.text,
      _locationController.text,
      _salaryController.text,
      _jobTypeController.text,
      1,
      _imageUrlController.text.isNotEmpty ? _imageUrlController.text : null,
    ]);

    setState(() => _isLoading = false);

    if (rowsAffected > 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ โพสต์งานสำเร็จ")));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("❌ เกิดข้อผิดพลาด")));
    }
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA), // ฟ้าอ่อน
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 20, 60, 110),
        elevation: 0,
        title: const Text(
          'โพสต์งานใหม่',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: _cancel,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildTextField(_companyController, 'รายละเอียดงานคร่าวๆ'),
                const SizedBox(height: 16),
                _buildTextField(
                  _qualificationsController,
                  'คุณสมบัติที่ต้องการ',
                ),
                const SizedBox(height: 16),
                _buildTextField(_positionController, 'ตำแหน่ง'),
                const SizedBox(height: 16),
                _buildTextField(_locationController, 'ที่ตั้งบริษัท'),
                const SizedBox(height: 16),
                _buildTextField(
                  _salaryController,
                  'เงินเดือน',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                _buildTextField(_jobTypeController, 'ประเภทงาน'),
                const SizedBox(height: 16),
                _buildTextField(_imageUrlController, 'ลิงก์รูปภาพ (ถ้ามี)'),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _postJob,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: const Color.fromARGB(
                            255,
                            20,
                            60,
                            110,
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'โพสต์งาน',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _cancel,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: const Color.fromARGB(
                            255,
                            207,
                            41,
                            29,
                          ),
                        ),
                        child: const Text(
                          'ยกเลิก',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black87),
        filled: true,
        fillColor: Colors.white.withOpacity(0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      validator: (value) =>
          value == null || value.isEmpty ? 'กรุณากรอก$label' : null,
    );
  }
}
