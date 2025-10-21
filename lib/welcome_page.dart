import 'package:flutter/material.dart';
import 'login_page1.dart'; // import หน้า LoginPage

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand, // ✅ ทำให้ background เต็มจอ
        children: [
          // Background image
          Image.asset(
            'assets/image/building.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          // Overlay
          Container(color: Colors.black.withOpacity(0.6)),
          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // ✅ จัดตรงกลางจอ
              children: [
                const Spacer(flex: 2), // ดันลงมา
                // ข้อความต้อนรับ
                const Text(
                  'ยินดีต้อนรับ',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 30),

                // โลโก้
                Image.asset(
                  'assets/image/logoeiei.png',
                  width: 350,
                  height: 150,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 20),

                // Tagline
                const Text(
                  'Find your dream job, safe and smart',
                  style: TextStyle(
                    fontSize: 18, // ✅ ขยาย font
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),

                const Spacer(flex: 3), // ดันปุ่มลงไปด้านล่าง
                // ปุ่ม Get Started
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[700],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                      ),
                      elevation: 5,
                    ),
                    child: const Text(
                      'เริ่มต้นการใช้งาน',
                      style: TextStyle(
                        fontSize: 20, // ✅ ปุ่มตัวใหญ่ขึ้น
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),

                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
