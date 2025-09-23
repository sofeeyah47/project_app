import 'package:flutter/material.dart';
import 'db.dart';
import 'package:intl/intl.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Controllers for form fields
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Job Seeker Fields
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dateOfBirthController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _educationController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();

  // Employer Fields
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _contactNameController = TextEditingController();
  final TextEditingController _companyPhoneController = TextEditingController();
  final TextEditingController _companyDescriptionController =
      TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  bool _isLoading = false;
  int _selectedTab = 0; // 0 = Job Seeker, 1 = Employer

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _dateOfBirthController.dispose();
    _addressController.dispose();
    _educationController.dispose();
    _summaryController.dispose();
    _companyNameController.dispose();
    _contactNameController.dispose();
    _companyPhoneController.dispose();
    _companyDescriptionController.dispose();
    _websiteController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dateOfBirthController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('รหัสผ่านไม่ตรงกัน')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      int result = 0;

      if (_selectedTab == 0) {
        // สมัครเป็นผู้หางาน
        result = await _dbHelper.execute(
          '''
          INSERT INTO JobSeekers 
          (first_name, last_name, email, password, phone, profile_picture, date_of_birth, address, education, summary)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            _firstNameController.text,
            _lastNameController.text,
            _emailController.text,
            _passwordController.text, // ⚠️ ควรแฮชก่อนบันทึกใน production
            _phoneController.text,
            '', // ส่งค่าว่างสำหรับ profile_picture
            _dateOfBirthController.text,
            _addressController.text,
            _educationController.text,
            _summaryController.text,
          ],
        );
      } else {
        // สมัครเป็นผู้จ้างงาน
        result = await _dbHelper.execute(
          '''
          INSERT INTO Employers 
          (company_name, contact_name, email, password_hash, phone, company_description, website, location, created_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
          ''',
          [
            _companyNameController.text,
            _contactNameController.text,
            _emailController.text,
            _passwordController.text, // ⚠️ ควรแฮชก่อนบันทึกใน production
            _companyPhoneController.text,
            _companyDescriptionController.text,
            _websiteController.text,
            _locationController.text,
          ],
        );
      }

      if (result > 0) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('สมัครสมาชิกสำเร็จ!')));
        Navigator.pop(context); // กลับไปหน้า Login
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('สมัครสมาชิกไม่สำเร็จ กรุณาลองใหม่อีกครั้ง'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
      print('Error during registration: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('สมัครสมาชิก'),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tab Selector
                Center(
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('ผู้หางาน')),
                      ButtonSegment(value: 1, label: Text('ผู้จ้างงาน')),
                    ],
                    selected: {_selectedTab},
                    onSelectionChanged: (Set<int> newSelection) {
                      setState(() {
                        _selectedTab = newSelection.first;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Email
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'อีเมล *'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'กรุณากรอกอีเมล';
                    } else if (!value.contains('@')) {
                      return 'รูปแบบอีเมลไม่ถูกต้อง';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Password
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'รหัสผ่าน *'),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Confirm Password
                TextFormField(
                  controller: _confirmPasswordController,
                  decoration: const InputDecoration(
                    labelText: 'ยืนยันรหัสผ่าน *',
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return 'รหัสผ่านไม่ตรงกัน';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // แสดงฟอร์มตามประเภทผู้ใช้
                if (_selectedTab == 0) ...[
                  // Job Seeker Form
                  const Text(
                    'ข้อมูลส่วนตัว',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(labelText: 'ชื่อ *'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'กรุณากรอกชื่อ' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(labelText: 'นามสกุล *'),
                    validator: (value) => value == null || value.isEmpty
                        ? 'กรุณากรอกนามสกุล'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'เบอร์โทรศัพท์',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value != null &&
                          value.isNotEmpty &&
                          RegExp(r'[a-zA-Z]').hasMatch(value)) {
                        return 'กรุณากรอกเฉพาะตัวเลข';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _dateOfBirthController,
                    decoration: InputDecoration(
                      labelText: 'วันเกิด',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () => _selectDateOfBirth(context),
                      ),
                    ),
                    readOnly: true,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(labelText: 'ที่อยู่'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _educationController,
                    decoration: const InputDecoration(labelText: 'การศึกษา'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _summaryController,
                    decoration: const InputDecoration(
                      labelText: 'ประวัติโดยย่อ',
                    ),
                    maxLines: 3,
                  ),
                ] else ...[
                  // Employer Form
                  const Text(
                    'ข้อมูลบริษัท',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _companyNameController,
                    decoration: const InputDecoration(
                      labelText: 'ชื่อบริษัท *',
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? 'กรุณากรอกชื่อบริษัท'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contactNameController,
                    decoration: const InputDecoration(
                      labelText: 'ชื่อผู้ติดต่อ *',
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? 'กรุณากรอกชื่อผู้ติดต่อ'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _companyPhoneController,
                    decoration: const InputDecoration(
                      labelText: 'เบอร์โทรศัพท์',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value != null &&
                          value.isNotEmpty &&
                          RegExp(r'[a-zA-Z]').hasMatch(value)) {
                        return 'กรุณากรอกเฉพาะตัวเลข';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _companyDescriptionController,
                    decoration: const InputDecoration(
                      labelText: 'คำอธิบายบริษัท',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _websiteController,
                    decoration: const InputDecoration(labelText: 'เว็บไซต์'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(labelText: 'สถานที่ตั้ง'),
                  ),
                ],

                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'สมัครสมาชิก',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                // Link to Login
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context); // กลับไปหน้า Login
                    },
                    child: const Text('มีบัญชีอยู่แล้ว? เข้าสู่ระบบ'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
