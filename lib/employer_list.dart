import 'package:flutter/material.dart';
import 'db.dart';
import 'employer_detail.dart'; // ✅ import หน้ารายละเอียด

class ApplicantListPage extends StatefulWidget {
  final int jobId; // งานที่ต้องการดู
  final int employerId; // นายจ้างที่ login อยู่

  const ApplicantListPage({
    super.key,
    required this.jobId,
    required this.employerId,
  });

  @override
  State<ApplicantListPage> createState() => _ApplicantListPageState();
}

class _ApplicantListPageState extends State<ApplicantListPage> {
  List<Map<String, dynamic>> applicants = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchApplicants();
  }

  Future<void> fetchApplicants() async {
    setState(() {
      isLoading = true;
    });

    final result = await DatabaseHelper().query(
      '''
      SELECT 
        a.application_id, a.job_id, a.job_seeker_id, a.status, 
        a.applied_at, a.updated_at, a.introduction, a.why_hire_me, a.message_to_employer,
        js.first_name, js.last_name, js.email, js.phone
      FROM Applications a
      JOIN JobSeekers js ON a.job_seeker_id = js.job_seeker_id
      JOIN Jobs j ON a.job_id = j.job_id
      WHERE a.job_id = ? AND j.employer_id = ? AND a.status = 'pending'
      ORDER BY a.applied_at DESC
      ''',
      [widget.jobId, widget.employerId],
    );

    setState(() {
      applicants = result;
      isLoading = false;
    });
  }

  Widget buildApplicantCard(Map<String, dynamic> applicant) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.person, size: 40, color: Colors.blue),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "${applicant['first_name']} ${applicant['last_name']}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text("Email: ${applicant['email']}"),
            Text("Phone: ${applicant['phone']}"),
            const Divider(height: 20, thickness: 1),
            Text("แนะนำตัว: ${applicant['introduction'] ?? '-'}"),
            Text("ทำไมควรเลือก: ${applicant['why_hire_me'] ?? '-'}"),
            Text(
              "ข้อความถึงนายจ้าง: ${applicant['message_to_employer'] ?? '-'}",
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 251, 221, 187),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    applicant['status'].toString().toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 243, 159, 33),
                    ),
                  ),
                ),
                Text(
                  "สมัครเมื่อ: ${applicant['applied_at']}",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "รายชื่อผู้สมัคร",
          style: TextStyle(color: Colors.white), // ✅ ใส่ตรงนี้
        ),
        backgroundColor: const Color.fromARGB(255, 20, 60, 110),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ), // ✅ เปลี่ยนสี icon ด้วย
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "มีผู้สมัครทั้งหมด: ${applicants.length} คน",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: applicants.isEmpty
                      ? const Center(
                          child: Text("ยังไม่มีผู้สมัครสำหรับงานนี้"),
                        )
                      : ListView.builder(
                          itemCount: applicants.length,
                          itemBuilder: (context, index) {
                            final applicant = applicants[index];
                            return GestureDetector(
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EmployerDetailPage(
                                      applicant: applicant,
                                    ),
                                  ),
                                );
                                // รีเฟรชเมื่อกลับมาจากหน้ารายละเอียด
                                if (result == true) {
                                  fetchApplicants();
                                }
                              },
                              child: buildApplicantCard(applicant),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
