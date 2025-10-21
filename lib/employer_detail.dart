import 'package:flutter/material.dart';
import 'db.dart';
import 'employer_post_job_page.dart';
import 'employer_profile_page.dart';

class EmployerDetailPage extends StatefulWidget {
  final Map<String, dynamic> applicant;

  const EmployerDetailPage({super.key, required this.applicant});

  @override
  State<EmployerDetailPage> createState() => _EmployerDetailPageState();
}

class _EmployerDetailPageState extends State<EmployerDetailPage> {
  late Map<String, dynamic> applicant;
  String? profilePictureUrl; // สำหรับเก็บ URL รูปจาก JobSeekers
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    applicant = Map<String, dynamic>.from(widget.applicant);
    fetchProfilePicture();
  }

  // ฟังก์ชันดึงรูปโปรไฟล์จาก JobSeekers
  Future<void> fetchProfilePicture() async {
    try {
      final jobSeekerId = applicant['job_seeker_id'];
      if (jobSeekerId != null) {
        final result = await DatabaseHelper().query(
          'SELECT profile_picture FROM JobSeekers WHERE job_seeker_id = ?',
          [jobSeekerId],
        );

        setState(() {
          profilePictureUrl =
              (result.isNotEmpty &&
                  result.first['profile_picture'] != null &&
                  (result.first['profile_picture'] as String).isNotEmpty)
              ? result.first['profile_picture']
              : null;
          isLoading = false;
        });
      } else {
        setState(() {
          profilePictureUrl = null;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        profilePictureUrl = null;
        isLoading = false;
      });
    }
  }

  // ฟังก์ชันอัปเดตสถานะ
  Future<void> updateStatus(String newStatus) async {
    final rowsAffected = await DatabaseHelper().execute(
      '''
      UPDATE Applications 
      SET status = ?, updated_at = NOW() 
      WHERE application_id = ?
      ''',
      [newStatus, applicant['application_id']],
    );

    if (rowsAffected > 0) {
      setState(() {
        applicant['status'] = newStatus;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("อัปเดตสถานะเป็น $newStatus สำเร็จ")),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("❌ อัปเดตสถานะไม่สำเร็จ")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB3D7FF),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 20, 60, 110),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset(
          'assets/image/logoeiei.png',
          height: 130,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  // รูปโปรไฟล์
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        final userId = applicant['job_seeker_id'] ?? 0;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                EmployerProfileScreen(employerId: userId),
                          ),
                        );
                      },
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                          image: DecorationImage(
                            fit: BoxFit.cover,
                            image:
                                (profilePictureUrl != null &&
                                    profilePictureUrl!.isNotEmpty)
                                ? NetworkImage(profilePictureUrl!)
                                : const NetworkImage(
                                    'https://via.placeholder.com/150',
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ชื่อ-ตำแหน่ง
                  Center(
                    child: Column(
                      children: [
                        Text(
                          "${applicant['first_name'] ?? '-'} ${applicant['last_name'] ?? '-'}",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          applicant['position'] ?? 'ตำแหน่ง: -',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Email
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('📧', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Email : ${applicant['email'] ?? '-'}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Phone
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('📞', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "เบอร์โทรศัพท์ : ${applicant['phone'] ?? '-'}",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Address
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🏠', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "ที่อยู่ : ${applicant['address'] ?? '-'}",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // แนะนำตัว
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💬', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "แนะนำตัว:\n${applicant['introduction'] ?? '-'}",
                          style: const TextStyle(fontSize: 16, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // ทำไมควรเลือก
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('⭐', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "ทำไมควรเลือกฉัน:\n${applicant['why_hire_me'] ?? '-'}",
                          style: const TextStyle(fontSize: 16, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // ข้อความถึงนายจ้าง
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('📩', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "ข้อความถึงนายจ้าง:\n${applicant['message_to_employer'] ?? '-'}",
                          style: const TextStyle(fontSize: 16, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(thickness: 1, height: 1),
                  const SizedBox(height: 20),

                  // ปุ่มตอบรับ / ปฏิเสธ
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SizedBox(
                        width: 140,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: applicant['status'] == 'pending'
                              ? () => updateStatus('accepted')
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text(
                            'ตอบรับ',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 140,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: applicant['status'] == 'pending'
                              ? () => updateStatus('rejected')
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text(
                            'ปฏิเสธ',
                            style: TextStyle(fontSize: 18, color: Colors.white),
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
}
