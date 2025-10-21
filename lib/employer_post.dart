import 'package:flutter/material.dart';

void main() {
  runApp(const MontrackApp());
}

class MontrackApp extends StatelessWidget {
  const MontrackApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Montrack',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const Center(child: Text('หน้า Home', style: TextStyle(fontSize: 24))),
    const PortFormPage(), // เมื่อกดไอคอนบวกจะไปหน้าโพสต์
    const Center(child: Text('หน้าแจ้งเตือน', style: TextStyle(fontSize: 24))),
    const Center(child: Text('หน้าโปรไฟล์', style: TextStyle(fontSize: 24))),
    const Center(child: Text('หน้า Settings', style: TextStyle(fontSize: 24))),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black87,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.white70,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle, size: 36),
            label: 'Add',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// ==================== PortFormPage ====================

class PortFormPage extends StatefulWidget {
  const PortFormPage({Key? key}) : super(key: key);

  @override
  State<PortFormPage> createState() => _PortFormPageState();
}

class _PortFormPageState extends State<PortFormPage> {
  final _companyController = TextEditingController();
  final _skillsController = TextEditingController();
  final _positionController = TextEditingController();
  final _salaryController = TextEditingController();

  @override
  void dispose() {
    _companyController.dispose();
    _skillsController.dispose();
    _positionController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  void _post() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('โพสต์ข้อมูลเรียบร้อย')));
  }

  void _cancel() {
    _companyController.clear();
    _skillsController.clear();
    _positionController.clear();
    _salaryController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9FD0FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9FD0FF),
        elevation: 0,
        title: Row(
          children: [
            Image.network(
              'https://i.imgur.com/2nCt3Sbl.png',
              height: 32,
              width: 32,
            ),
            const SizedBox(width: 8),
            const Text(
              'Montrack',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Port',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            _buildTextInput('ชื่อบริษัท', _companyController),
            const SizedBox(height: 12),
            _buildTextInput('คุณสมบัติที่ต้องการ', _skillsController),
            const SizedBox(height: 12),
            _buildTextInput('ตำแหน่ง', _positionController),
            const SizedBox(height: 12),
            _buildTextInput('เงินเดือน', _salaryController),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _post,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6CA8FF),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text(
                      'โพสต์',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _cancel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text(
                      'ยกเลิก',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextInput(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        fillColor: Colors.white,
        filled: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
