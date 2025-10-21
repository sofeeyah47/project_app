import 'package:flutter/material.dart';
import 'db.dart';
import 'employer_edit_form.dart';

class EditJobPage extends StatefulWidget {
  final int jobId;
  final int employerId;

  const EditJobPage({super.key, required this.jobId, required this.employerId});

  @override
  State<EditJobPage> createState() => _EditJobPageState();
}

class _EditJobPageState extends State<EditJobPage> {
  Map<String, dynamic>? employerData;
  Map<String, dynamic>? jobData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      final employerResult = await DatabaseHelper().query(
        'SELECT company_name FROM Employers WHERE employer_id = ?',
        [widget.employerId],
      );

      final jobResult = await DatabaseHelper().query(
        'SELECT * FROM Jobs WHERE job_id = ?',
        [widget.jobId],
      );

      setState(() {
        employerData = employerResult.isNotEmpty ? employerResult.first : {};
        jobData = jobResult.isNotEmpty ? jobResult.first : {};
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching data: $e');
      setState(() => isLoading = false);
    }
  }

  // ฟังก์ชันปิดการรับสมัคร
  Future<void> _closeJob() async {
    if (jobData == null) return;

    final rowsAffected = await DatabaseHelper().execute(
      'UPDATE Jobs SET is_open = 0 WHERE job_id = ?',
      [widget.jobId],
    );

    if (rowsAffected > 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('✅ ปิดรับสมัครแล้ว')));
      fetchData(); // รีเฟรชข้อมูล
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('❌ เกิดข้อผิดพลาด')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    bool isOpen = jobData?['is_open'] == 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // รูปงานเต็มการ์ด
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
              child: Image.network(
                jobData?['image_url'] ??
                    'https://via.placeholder.com/800x400?text=Job+Image',
                width: double.infinity,
                height: screenHeight * 0.5,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 25),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ชื่อบริษัท
                  Text(
                    employerData?['company_name'] ?? 'ชื่อบริษัท',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // รายละเอียดงาน
                  Text(
                    'ตำแหน่ง: ${jobData?['title'] ?? '-'}\n'
                    'รายละเอียด: ${jobData?['description'] ?? '-'}\n'
                    'คุณสมบัติ: ${jobData?['requirements'] ?? '-'}\n'
                    'สถานที่: ${jobData?['location'] ?? '-'}\n'
                    'เงินเดือน: ${jobData?['salary_range'] ?? '-'}\n'
                    'ประเภทงาน: ${jobData?['job_type'] ?? '-'}',
                    style: const TextStyle(fontSize: 15, height: 1.5),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    children: [
                      // ปุ่มแก้ไข
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditJobFormPage(
                                  jobId: widget.jobId,
                                  employerId: widget.employerId,
                                ),
                              ),
                            );

                            if (result == true) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('แก้ไขงานสำเร็จ')),
                              );
                              fetchData();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text(
                            'แก้ไข',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // ปุ่มปิดรับสมัครแบบ Dynamic
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isOpen ? _closeJob : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isOpen ? Colors.red : Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(
                            isOpen ? 'ปิดการรับสมัคร' : '❌ ปิดรับสมัครแล้ว',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
