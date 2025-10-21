import 'package:flutter/material.dart';
import 'db.dart';
import 'job_detail_page.dart';
import 'applied_jobs_screen.dart';
import 'profile_page.dart';
import 'settings_page.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  const HomeScreen({super.key, required this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String userName = "";
  String? profilePictureUrl;
  int selectedCategoryIndex = 0;
  final List<String> categories = ["All", "Engineering", "IT", "Sell", "Chef"];
  List<Map<String, String>> jobs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserProfile();
    fetchJobs();
  }

  // โหลดข้อมูลผู้ใช้พร้อมรูปโปรไฟล์
  Future<void> fetchUserProfile() async {
    try {
      final dbHelper = DatabaseHelper();
      final results = await dbHelper.query(
        "SELECT first_name, last_name, profile_picture FROM JobSeekers WHERE job_seeker_id = ?",
        [widget.userId],
      );
      if (results.isNotEmpty) {
        setState(() {
          userName =
              "${results.first["first_name"] ?? ""} ${results.first["last_name"] ?? ""}";
          profilePictureUrl = results.first["profile_picture"];
        });
      }
    } catch (e) {
      print("Error fetching user profile: $e");
    }
  }

  Future<void> fetchJobs() async {
    try {
      final dbHelper = DatabaseHelper();
      final results = await dbHelper.query(
        "SELECT job_id, title, description, location, job_type FROM Jobs WHERE is_open = 1",
        [],
      );
      setState(() {
        jobs = results
            .map(
              (job) => {
                "job_id": job["job_id"].toString(),
                "title": job["title"]?.toString() ?? "",
                "description": job["description"]?.toString() ?? "",
                "location": job["location"]?.toString() ?? "",
                "category": job["job_type"]?.toString() ?? "Other",
              },
            )
            .toList();
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching jobs: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    switch (index) {
      case 0:
        break; // Home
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
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> filteredJobs = jobs.where((job) {
      return selectedCategoryIndex == 0 ||
          job["category"] == categories[selectedCategoryIndex];
    }).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 20, 60, 110),
              Color.fromARGB(255, 33, 110, 190),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundImage:
                          profilePictureUrl != null &&
                              profilePictureUrl!.isNotEmpty
                          ? NetworkImage(profilePictureUrl!)
                          : const AssetImage('assets/image/default_profile.jpg')
                                as ImageProvider,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      userName.isNotEmpty ? "Hi $userName!" : "Hi!",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(
                        Icons.assignment_turned_in,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                AppliedJobsScreen(userId: widget.userId),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                const Text(
                  "Where you want to go?",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 45,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final bool isSelected = index == selectedCategoryIndex;
                      return Padding(
                        padding: EdgeInsets.only(
                          right: index == categories.length - 1 ? 0 : 15,
                        ),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCategoryIndex = index;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.orange
                                  : Colors.white.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              categories[index],
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black87,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : filteredJobs.isEmpty
                      ? const Center(
                          child: Text(
                            "No jobs available",
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredJobs.length,
                          itemBuilder: (context, index) {
                            final job = filteredJobs[index];
                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              margin: const EdgeInsets.only(bottom: 15),
                              child: ListTile(
                                title: Text(job["title"]!),
                                subtitle: Text(
                                  "${job["description"]!}\nLocation: ${job["location"]!}\nType: ${job["category"]!}",
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => JobDetailPage(
                                        jobId: int.parse(job["job_id"]!),
                                        userId: widget.userId,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF154478),
        unselectedItemColor: Colors.grey,
        backgroundColor: const Color.fromARGB(255, 234, 244, 252),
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
        ],
      ),
    );
  }
}
