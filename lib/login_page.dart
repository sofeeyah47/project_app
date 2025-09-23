import 'package:flutter/material.dart';
import 'signup_page.dart'; // import หน้า SignUpPage
import 'db1.dart'; // import DatabaseHelper ที่คุณสร้างไว้
import 'job_list_page.dart'; // import หน้า JobListPage

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // สร้าง Controller สำหรับดึงค่าจาก TextField
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // สร้างตัวแปรสำหรับจัดการสถานะการโหลดและข้อผิดพลาด
  bool _isLoading = false;
  String? _errorMessage;

  // ฟังก์ชันสำหรับจัดการการล็อกอิน
  Future<void> _login() async {
    setState(() {
      _isLoading = true; // เริ่มการโหลด
      _errorMessage = null; // ล้างข้อความผิดพลาดเดิม
    });

    final email = _emailController.text;
    final password = _passwordController.text;

    // เช็คว่าผู้ใช้กรอกข้อมูลครบถ้วนหรือไม่
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'กรุณากรอกอีเมลและรหัสผ่าน';
        _isLoading = false;
      });
      return;
    }

    // สร้างอินสแตนซ์ของ DatabaseHelper
    final dbHelper = DatabaseHelper();

    // ดึงข้อมูลผู้ใช้จากฐานข้อมูล
    try {
      // NOTE: ในแอปจริง คุณควรใช้การเข้ารหัสรหัสผ่าน (hashing)
      // ก่อนส่งไปตรวจสอบกับฐานข้อมูลเพื่อความปลอดภัย
      final results = await dbHelper.query(
        "SELECT * FROM JobSeekers WHERE email = ? AND password = ?",
        [email, password],
      );

      if (results != null && results.isNotEmpty) {
        // ล็อกอินสำเร็จ: ไปยังหน้า JobListPage
        print('Login Successful!');
        // ใช้ Navigator.pushReplacement เพื่อป้องกันการย้อนกลับมาที่หน้า Login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const JobListPage()),
        );
      } else {
        // ล็อกอินไม่สำเร็จ: แสดงข้อความผิดพลาด
        setState(() {
          _errorMessage = 'อีเมลหรือรหัสผ่านไม่ถูกต้อง';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'เกิดข้อผิดพลาดในการเชื่อมต่อ: $e';
      });
    } finally {
      setState(() {
        _isLoading = false; // สิ้นสุดการโหลด
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Header รูปภาพด้านบน
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: MyClipper(),
              child: Container(
                height: 350,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(
                      'https://www.purina.co.th/sites/default/files/styles/ttt_image_930/public/2024-02/BREED_Hero_Chinchilla_500%E2%80%8A%C3%97%E2%80%8A473.webp?itok=kLt23eWD',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          // เนื้อหาหลัก
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const SizedBox(height: 150),
                    Image.network(
                      'https://www.purina.co.th/sites/default/files/styles/ttt_image_930/public/2024-02/BREED_Hero_Chinchilla_500%E2%80%8A%C3%97%E2%80%8A473.webp?itok=kLt23eWD',
                      height: 50,
                    ),
                    const SizedBox(height: 50),

                    // Container ครอบทั้งฟอร์ม + ปุ่ม + ข้อความลงทะเบียน
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            spreadRadius: 2,
                            blurRadius: 7,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        children: <Widget>[
                          // Email
                          TextField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              hintText: 'Email',
                              filled: true,
                              fillColor: const Color(0xFFE3F2FD),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 20),
                          // Password
                          TextField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: 'Password',
                              filled: true,
                              fillColor: const Color(0xFFE3F2FD),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          // ปุ่มลงชื่อเข้าใช้
                          ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : _login, // ปิดการใช้งานปุ่มขณะโหลด
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF9933),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 80,
                                vertical: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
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
                                    'ลงชื่อเข้าใช้',
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                          if (_errorMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          const SizedBox(height: 20),
                          // ข้อความลงทะเบียน
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Text(
                                'ต้องการลงทะเบียนสมาชิก? ',
                                style: TextStyle(color: Colors.black),
                              ),
                              GestureDetector(
                                onTap: () {
                                  // เมื่อกดไปหน้า SignUpPage
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => SignUpPage(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'ลงทะเบียนสมาชิก',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Clipper สำหรับ header
class MyClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.85);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height * 0.85,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
