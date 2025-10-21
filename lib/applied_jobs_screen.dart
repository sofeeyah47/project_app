import 'package:flutter/material.dart';
import 'db.dart';
import 'job_detail_page.dart';
import 'job_list_page.dart';
import 'profile_page.dart';
import 'settings_page.dart';

class AppliedJobsScreen extends StatefulWidget {
  final int userId;
  const AppliedJobsScreen({super.key, required this.userId});

  @override
  State<AppliedJobsScreen> createState() => _AppliedJobsScreenState();
}

class _AppliedJobsScreenState extends State<AppliedJobsScreen> {
  List<AppliedJob> allJobs = [];
  List<AppliedJob> filteredJobs = [];
  bool isLoading = true;
  String selectedStatus = 'ทั้งหมด';
  int _selectedIndex = 1;

  @override
  void initState() {
    super.initState();
    fetchAppliedJobs();
  }

  Future<void> fetchAppliedJobs() async {
    try {
      final dbHelper = DatabaseHelper();
      final results = await dbHelper.query(
        '''
        SELECT j.title, j.location, a.status
        FROM Applications a
        JOIN Jobs j ON a.job_id = j.job_id
        WHERE a.job_seeker_id = ?
        ORDER BY a.applied_at DESC
        ''',
        [widget.userId],
      );

      allJobs = results.map((job) {
        String statusText = '';
        Color statusColor = Colors.grey;
        if (job['status'] == 'accepted') {
          statusText = 'ตอบรับ';
          statusColor = Colors.green;
        } else if (job['status'] == 'rejected') {
          statusText = 'ปฏิเสธ';
          statusColor = Colors.red;
        } else {
          statusText = 'รอดำเนินการ';
          statusColor = Colors.orange;
        }

        return AppliedJob(
          title: job['title'] ?? '',
          status: statusText,
          distance: '2KM',
          location: job['location'] ?? '',
          statusColor: statusColor,
        );
      }).toList();

      filterJobs();
      setState(() => isLoading = false);
    } catch (e) {
      print("Error fetching applied jobs: $e");
      setState(() => isLoading = false);
    }
  }

  void filterJobs() {
    setState(() {
      if (selectedStatus == 'ทั้งหมด') {
        filteredJobs = allJobs;
      } else {
        filteredJobs = allJobs
            .where((job) => job.status == selectedStatus)
            .toList();
      }
    });
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "งานที่สมัครแล้ว",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Color.fromARGB(255, 20, 60, 110),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Color.fromARGB(255, 221, 236, 255),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                margin: const EdgeInsets.symmetric(
                  vertical: 40,
                  horizontal: 10,
                ),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Row(
                      children: ['ทั้งหมด', 'ตอบรับ', 'ปฏิเสธ'].map((status) {
                        bool isSelected = selectedStatus == status;
                        Color bg = isSelected
                            ? const Color(0xFF154478)
                            : Colors.white;
                        Color text = isSelected
                            ? Colors.white
                            : (status == 'ตอบรับ'
                                  ? Colors.green
                                  : status == 'ปฏิเสธ'
                                  ? Colors.red
                                  : Colors.black);
                        Color border = text;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: GestureDetector(
                            onTap: () {
                              selectedStatus = status;
                              filterJobs();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: border, width: 1.5),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  color: text,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: filteredJobs.isEmpty
                          ? const Center(child: Text('ยังไม่มีงานที่สมัคร'))
                          : ListView.builder(
                              itemCount: filteredJobs.length,
                              itemBuilder: (context, index) =>
                                  JobCard(job: filteredJobs[index]),
                            ),
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF154478),
        unselectedItemColor: Colors.black54,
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

class AppliedJob {
  final String title;
  final String status;
  final String distance;
  final String location;
  final Color statusColor;

  AppliedJob({
    required this.title,
    required this.status,
    required this.distance,
    required this.location,
    required this.statusColor,
  });
}

class JobCard extends StatelessWidget {
  final AppliedJob job;
  const JobCard({required this.job, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ชื่อ "งาน" + สถานะ
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    job.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: job.statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(job.status, style: TextStyle(color: job.statusColor)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // สถานที่
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    job.location,
                    style: const TextStyle(color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
