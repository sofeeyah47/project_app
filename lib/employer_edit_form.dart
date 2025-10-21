import 'package:flutter/material.dart';
import 'db.dart';

class EditJobFormPage extends StatefulWidget {
  final int jobId;
  final int employerId;

  const EditJobFormPage({
    super.key,
    required this.jobId,
    required this.employerId,
  });

  @override
  State<EditJobFormPage> createState() => _EditJobFormPageState();
}

class _EditJobFormPageState extends State<EditJobFormPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _qualificationsController =
      TextEditingController();
  final TextEditingController _positionController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _jobTypeController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJobData();
  }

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

  Future<void> _loadJobData() async {
    final result = await DatabaseHelper().query(
      'SELECT * FROM Jobs WHERE job_id = ? AND employer_id = ?',
      [widget.jobId, widget.employerId],
    );

    if (result.isNotEmpty) {
      final job = result.first;
      setState(() {
        // แปลงทุกค่าเป็น String
        _companyController.text = job['description']?.toString() ?? '';
        _qualificationsController.text = job['requirements']?.toString() ?? '';
        _positionController.text = job['title']?.toString() ?? '';
        _salaryController.text = job['salary_range']?.toString() ?? '';
        _locationController.text = job['location']?.toString() ?? '';
        _jobTypeController.text = job['job_type']?.toString() ?? '';
        _imageUrlController.text = job['image_url']?.toString() ?? '';
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateJob() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final sql = """
      UPDATE Jobs SET
        title = ?,
        description = ?,
        requirements = ?,
        location = ?,
        salary_range = ?,
        job_type = ?,
        image_url = ?,
        updated_at = NOW()
      WHERE job_id = ? AND employer_id = ?
    """;

    final rowsAffected = await DatabaseHelper().execute(sql, [
      _positionController.text,
      _companyController.text,
      _qualificationsController.text,
      _locationController.text,
      _salaryController.text,
      _jobTypeController.text,
      _imageUrlController.text,
      widget.jobId,
      widget.employerId,
    ]);

    setState(() => _isLoading = false);

    if (rowsAffected > 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ แก้ไขงานสำเร็จ")));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("❌ เกิดข้อผิดพลาด")));
    }
  }

  void _cancel() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF90BEEA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF90BEEA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: _cancel,
        ),
        title: const Text("แก้ไขงาน", style: TextStyle(color: Colors.black87)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField(
                        _companyController,
                        'รายละเอียดงานคร่าวๆ',
                      ),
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
                      _buildTextField(
                        _imageUrlController,
                        'ลิงก์รูปภาพ (ถ้ามี)',
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _updateJob,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  55,
                                  118,
                                  206,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text(
                                'บันทึก',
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
                                backgroundColor: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text(
                                'ยกเลิก',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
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
        fillColor: Colors.white.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'กรุณากรอก $label';
        return null;
      },
    );
  }
}
