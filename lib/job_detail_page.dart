import 'package:flutter/material.dart';
import 'db.dart';
import 'job_application_page.dart';
import 'job_list_page.dart';
import 'profile_page.dart';
import 'settings_page.dart';
import 'applied_jobs_screen.dart';
import 'saved_jobs_screen.dart'; // ✅ import saved jobs page

class JobDetailPage extends StatefulWidget {
  final int jobId;
  final int userId;

  const JobDetailPage({super.key, required this.jobId, required this.userId});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  Map<String, String> job = {};
  bool isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchJobDetail();
  }

  Future<void> fetchJobDetail() async {
    try {
      final dbHelper = DatabaseHelper();
      final results = await dbHelper.query(
        "SELECT job_id, title, description, location, job_type, image_url FROM Jobs WHERE job_id = ?",
        [widget.jobId],
      );

      if (results.isNotEmpty) {
        final j = results.first;
        setState(() {
          job = {
            "job_id": j["job_id"].toString(),
            "title": j["title"]?.toString() ?? "",
            "description": j["description"]?.toString() ?? "",
            "location": j["location"]?.toString() ?? "",
            "job_type": j["job_type"]?.toString() ?? "",
            "image_url": j["image_url"]?.toString() ?? "", // ✅ ดึงรูปบริษัท
          };
          isLoading = false;
        });
      }
    } catch (e) {
      print("❌ Error fetching job detail: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> saveJob() async {
    try {
      final dbHelper = DatabaseHelper();

      await dbHelper.insert("SavedJobs", {
        "job_id": widget.jobId,
        "job_seeker_id": widget.userId,
        "saved_at": DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("บันทึกงานแล้ว! ✅")));
      }
    } catch (e) {
      print("❌ Error saving job: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("ไม่สามารถบันทึกงานได้ ❌")),
        );
      }
    }
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;

    setState(() => _selectedIndex = index);

    Widget nextPage;
    switch (index) {
      case 0:
        nextPage = HomeScreen(userId: widget.userId);
        break;
      case 1:
        nextPage = AppliedJobsScreen(userId: widget.userId);
        break;
      case 2:
        nextPage = ProfileScreen(userId: widget.userId);
        break;
      case 3:
        nextPage = SettingsScreen(userId: widget.userId);
        break;
      case 4:
        nextPage = SavedJobsScreen(userId: widget.userId);
        break;
      default:
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => nextPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Image Section with Back Button ---
            Stack(
              children: [
                job["image_url"] != null && job["image_url"]!.isNotEmpty
                    ? Image.network(
                        job["image_url"]!,
                        width: double.infinity,
                        height: 380,
                        fit: BoxFit.cover,
                      )
                    : Image.network(
                        'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=800&q=80',
                        width: double.infinity,
                        height: 250,
                        fit: BoxFit.cover,
                      ),
                Positioned(
                  top: 40,
                  left: 16,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black45,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // --- Job Details Section ---
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job["title"] ?? "Untitled Job",
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.redAccent,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        job["location"] ?? "-",
                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                      ),
                      const SizedBox(width: 20),
                      const Icon(
                        Icons.category,
                        color: Colors.blueAccent,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        job["job_type"] ?? "-",
                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Job Description",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    job["description"] ?? "No description available.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[800],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --- Apply & Save Buttons ---
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => JobApplicationPage(
                                  jobId: widget.jobId,
                                  userId: widget.userId,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 5,
                          ),
                          child: const Text(
                            'สมัครทันที',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: saveJob,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 3,
                          ),
                          child: const Text(
                            'บันทึก',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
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
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Applied'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Saved'),
        ],
      ),
    );
  }
}
