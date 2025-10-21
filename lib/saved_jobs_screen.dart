import 'package:flutter/material.dart';
import 'db.dart';
import 'job_list_page.dart';
import 'applied_jobs_screen.dart';
import 'profile_page.dart';
import 'settings_page.dart';
import 'job_detail_page.dart'; // ✅ import หน้า detail

class SavedJobsScreen extends StatefulWidget {
  final int userId;

  const SavedJobsScreen({super.key, required this.userId});

  @override
  State<SavedJobsScreen> createState() => _SavedJobsScreenState();
}

class _SavedJobsScreenState extends State<SavedJobsScreen> {
  int _selectedIndex = -1;
  List<Map<String, dynamic>> savedJobs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSavedJobs();
  }

  Future<void> loadSavedJobs() async {
    setState(() {
      isLoading = true;
    });

    try {
      List<Map<String, dynamic>> results = await DatabaseHelper().query(
        'SELECT j.job_id, j.title, j.location, j.salary_range '
        'FROM Jobs j '
        'JOIN SavedJobs s ON j.job_id = s.job_id '
        'WHERE s.job_seeker_id = ?',
        [widget.userId],
      );

      setState(() {
        savedJobs = results;
        isLoading = false;
      });
    } catch (e) {
      print('Error loading saved jobs: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  /// ✅ ฟังก์ชันยกเลิกการบันทึกงาน
  Future<void> unsaveJob(int jobId) async {
    try {
      final dbHelper = DatabaseHelper();
      final rows = await dbHelper.execute(
        'DELETE FROM SavedJobs WHERE job_id = ? AND job_seeker_id = ?',
        [jobId, widget.userId],
      );

      if (rows > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("ยกเลิกการบันทึกงานแล้ว ❌")),
        );
        await loadSavedJobs(); // refresh list
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("ไม่สามารถยกเลิกการบันทึกได้")),
        );
      }
    } catch (e) {
      print("Error unsaving job: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เกิดข้อผิดพลาดในการยกเลิกการบันทึก")),
      );
    }
  }

  void _onItemTapped(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(userId: widget.userId),
          ),
        );
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AppliedJobsScreen(userId: widget.userId),
          ),
        );
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileScreen(userId: widget.userId),
          ),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SettingsScreen(userId: widget.userId),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "งานที่บันทึกไว้",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 20, 60, 110),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : savedJobs.isEmpty
          ? const Center(child: Text("คุณยังไม่มีงานที่บันทึกไว้"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: savedJobs.length,
              itemBuilder: (context, index) {
                final job = savedJobs[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    title: Text(
                      job['title'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 20, 60, 110),
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text("Location: ${job['location']}"),
                        Text("Salary: ${job['salary_range']}"),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () {
                        // ✅ ยืนยันก่อนลบ
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("ยกเลิกการบันทึก"),
                            content: const Text(
                              "คุณต้องการยกเลิกการบันทึกงานนี้หรือไม่?",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("ยกเลิก"),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  unsaveJob(job['job_id']);
                                },
                                child: const Text(
                                  "ยืนยัน",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    // ✅ เมื่อกดที่รายการ จะไปหน้า JobDetailPage
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => JobDetailPage(
                            jobId: job['job_id'],
                            userId: widget.userId,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color.fromARGB(255, 33, 110, 190),
        unselectedItemColor: Colors.grey,
        backgroundColor: const Color.fromARGB(255, 234, 244, 252),
        currentIndex: _selectedIndex == -1 ? 0 : _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Applied'),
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
