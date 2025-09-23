import 'package:flutter/material.dart';
import 'login_page.dart';
import 'db.dart'; // DatabaseHelper

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();

  String _education = 'ปริญญาตรี';
  bool _isLoading = false;
  String _message = "";

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _dobController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  Future<void> signup() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() {
        _message = "กรุณากรอกข้อมูลให้ถูกต้องและครบถ้วน.";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = "";
    });

    final dbHelper = DatabaseHelper();

    try {
      final result = await dbHelper.execute(
        "INSERT INTO JobSeekers (first_name, last_name, email, password, phone, address, date_of_birth, education, summary) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
        [
          _firstNameController.text.trim(),
          _lastNameController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _phoneController.text.trim(),
          _addressController.text.trim(),
          _dobController.text.trim(),
          _education,
          _summaryController.text.trim(),
        ],
      );

      if (result > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ สมัครสมาชิกสำเร็จ!"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      } else {
        setState(() {
          _message = "ไม่สามารถสมัครสมาชิกได้ โปรดลองอีกครั้ง.";
        });
      }
    } catch (e) {
      setState(() {
        _message = "เกิดข้อผิดพลาด: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("สมัครสมาชิก"),
        backgroundColor: const Color(0xFF5B9BD5),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              _buildTextFormField(
                controller: _firstNameController,
                labelText: "ชื่อ",
                validator: (value) => value!.isEmpty ? "กรุณากรอกชื่อ" : null,
              ),
              const SizedBox(height: 10),
              _buildTextFormField(
                controller: _lastNameController,
                labelText: "สกุล",
                validator: (value) =>
                    value!.isEmpty ? "กรุณากรอกนามสกุล" : null,
              ),
              const SizedBox(height: 10),
              _buildTextFormField(
                controller: _emailController,
                labelText: "Email",
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value!.isEmpty) return "กรุณากรอก email";
                  if (!value.contains('@')) return "รูปแบบ email ไม่ถูกต้อง";
                  return null;
                },
              ),
              const SizedBox(height: 10),
              _buildTextFormField(
                controller: _passwordController,
                labelText: "Password",
                obscureText: true,
                validator: (value) =>
                    value!.isEmpty ? "กรุณากรอกรหัสผ่าน" : null,
              ),
              const SizedBox(height: 10),
              _buildTextFormField(
                controller: _phoneController,
                labelText: "เบอร์โทร",
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              _buildTextFormField(
                controller: _addressController,
                labelText: "ที่อยู่",
              ),
              const SizedBox(height: 10),
              _buildTextFormField(
                controller: _dobController,
                labelText: "วันเกิด (YYYY-MM-DD)",
                keyboardType: TextInputType.datetime,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _education,
                items: ['มัธยมปลาย', 'ปริญญาตรี', 'ปริญญาโท', 'ปริญญาเอก']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => setState(() => _education = val!),
                decoration: const InputDecoration(
                  labelText: "ระดับการศึกษา",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              _buildTextFormField(
                controller: _summaryController,
                labelText: "สรุปประวัติ",
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: signup,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 50,
                          vertical: 15,
                        ),
                        backgroundColor: const Color(0xFF5B9BD5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        "สมัครสมาชิก",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
              const SizedBox(height: 20),
              Text(
                _message,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        border: const OutlineInputBorder(),
      ),
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      maxLines: maxLines,
    );
  }
}
