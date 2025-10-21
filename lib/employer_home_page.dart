import 'package:flutter/material.dart';
import 'db.dart';
import 'employer_list.dart'; // หน้า applicant list
import 'employer_post_job_page.dart';
import 'employer_profile_page.dart';
import 'employer_edit_job_page.dart';

// สร้างคลาส JobItem
class JobItem {
  final int jobId;
  final String title;
  final String jobType;
  final String imageUrl;

  JobItem({
    required this.jobId,
    required this.title,
    required this.jobType,
    required this.imageUrl,
  });
}

// Widget JobCard
class JobCard extends StatelessWidget {
  final JobItem job;
  final int employerId;
  const JobCard({super.key, required this.job, required this.employerId});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // ภาพเต็มการ์ด
            SizedBox(
              width: double.infinity,
              height: 180,
              child: Image.network(job.imageUrl, fit: BoxFit.cover),
            ),

            // Gradient Overlay
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),

            // ข้อความ Title & JobType
            Positioned(
              left: 12,
              bottom: 50,
              right: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    job.jobType,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),

            // ปุ่มด้านล่างขวา
            Positioned(
              bottom: 12,
              right: 12,
              child: Row(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ApplicantListPage(
                            jobId: job.jobId,
                            employerId: employerId,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlueAccent,
                      minimumSize: const Size(60, 30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'เรียกดู',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditJobPage(
                            jobId: job.jobId,
                            employerId: employerId,
                          ),
                        ),
                      );
                      if (result == true) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('แก้ไขงานสำเร็จ')),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      minimumSize: const Size(60, 30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'แก้ไข',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// หน้า Home หลัก พร้อม Query DB
class EmployerHomePage extends StatefulWidget {
  final int employerId;
  const EmployerHomePage({super.key, required this.employerId});

  @override
  State<EmployerHomePage> createState() => _EmployerHomePageState();
}

class _EmployerHomePageState extends State<EmployerHomePage> {
  String companyName = "";
  List<JobItem> jobs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchEmployerData();
  }

  Future<void> fetchEmployerData() async {
    setState(() => isLoading = true);

    // ดึงข้อมูล employer
    final employerResult = await DatabaseHelper().query(
      "SELECT company_name FROM Employers WHERE employer_id = ?",
      [widget.employerId],
    );

    if (employerResult.isNotEmpty) {
      companyName = employerResult.first['company_name'] ?? "";
    }

    // ดึงงานที่โพสโดย employer นี้
    final jobResult = await DatabaseHelper().query(
      '''
      SELECT job_id, title, job_type, image_url
      FROM Jobs
      WHERE employer_id = ?
      ''',
      [widget.employerId],
    );

    jobs = jobResult.map((row) {
      return JobItem(
        jobId: row['job_id'],
        title: row['title'] ?? '',
        jobType: row['job_type'] ?? '',
        imageUrl: row['image_url'] ?? "https://via.placeholder.com/150",
      );
    }).toList();

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          companyName.isNotEmpty
              ? "งานที่เปิดรับ - $companyName"
              : "งานที่เปิดรับ",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 20, 60, 110),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : jobs.isEmpty
          ? const Center(
              child: Text(
                "คุณยังไม่ได้โพสต์งาน",
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: jobs.length,
              itemBuilder: (context, index) {
                return JobCard(job: jobs[index], employerId: widget.employerId);
              },
            ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        selectedItemColor: const Color.fromARGB(255, 20, 60, 110),
        unselectedItemColor: const Color.fromARGB(255, 116, 130, 148),
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    PostJobPage(employerId: widget.employerId),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    EmployerProfileScreen(employerId: widget.employerId),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'หลัก'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'โพสต์'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'โปรไฟล์'),
        ],
      ),
    );
  }
}
