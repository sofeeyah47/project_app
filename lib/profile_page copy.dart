import 'package:flutter/material.dart';
import 'db.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'job_list_page.dart';
import 'applied_jobs_screen.dart';
import 'settings_page.dart';

// ---------- PROFILE SCREEN ----------
class ProfileScreen extends StatefulWidget {
  final int userId;
  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 2;
  Map<String, dynamic>? jobSeeker;
  bool isLoading = true;
  File? pickedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  String blobToString(dynamic blob) {
    if (blob == null) return '-';
    if (blob is Uint8List) return utf8.decode(blob);
    return blob.toString();
  }

  Future<void> loadProfile() async {
    setState(() => isLoading = true);
    try {
      jobSeeker = await DatabaseHelper().getJobSeekerProfile(widget.userId);
      if (jobSeeker != null) {
        jobSeeker!['education'] = blobToString(jobSeeker!['education']);
        jobSeeker!['summary'] = blobToString(jobSeeker!['summary']);
        if (jobSeeker!['date_of_birth'] != null) {
          jobSeeker!['date_of_birth'] = jobSeeker!['date_of_birth']
              .toString()
              .split(' ')[0];
        }
      }
    } catch (e) {
      print('Error loading profile: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เกิดข้อผิดพลาดในการโหลดโปรไฟล์")),
      );
    }
    setState(() => isLoading = false);
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      // ไม่จำกัดขนาดรูป
    );
    if (image != null) setState(() => pickedImage = File(image.path));
  }

  Future<void> uploadImage() async {
    if (pickedImage == null) return;

    var request = http.MultipartRequest(
      'POST',
      Uri.parse(
        'http://std.mcs.psu.ac.th/6520310003/html/upload/upload_profile_picture.php',
      ),
    );
    request.files.add(
      await http.MultipartFile.fromPath('file', pickedImage!.path),
    );
    request.fields['user_id'] = widget.userId.toString();

    var response = await request.send();
    if (response.statusCode == 200) {
      var respStr = await response.stream.bytesToString();
      var jsonResp = json.decode(respStr);
      if (jsonResp['success']) {
        String url = jsonResp['url'];

        setState(() {
          jobSeeker!['profile_picture'] = url;
          pickedImage = null;
        });

        // อัปเดตคอลัมน์ profile_picture ใน MySQL
        await DatabaseHelper().execute(
          "UPDATE JobSeekers SET profile_picture=? WHERE job_seeker_id=?",
          [url, widget.userId],
        );

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("อัปโหลดเรียบร้อย")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("อัปโหลดไม่สำเร็จ: ${jsonResp['msg']}")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เกิดข้อผิดพลาดในการเชื่อมต่อ")),
      );
    }
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (c) => HomeScreen(userId: widget.userId)),
        );
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (c) => AppliedJobsScreen(userId: widget.userId),
          ),
        );
        break;
      case 2:
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (c) => SettingsScreen(userId: widget.userId),
          ),
        );
        break;
    }
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blue.shade700, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0, bottom: 12.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade900,
        ),
      ),
    );
  }

  Future<void> _editProfile() async {
    if (jobSeeker == null) return;
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditProfileScreen(userId: widget.userId, data: jobSeeker!),
      ),
    );
    if (updated == true) loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("โปรไฟล์", style: TextStyle(color: Colors.white)),
        backgroundColor: Color.fromARGB(255, 20, 60, 110),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: _editProfile,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : jobSeeker == null
          ? const Center(child: Text("ไม่พบข้อมูลผู้ใช้งาน"))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Color.fromARGB(255, 20, 60, 110),
                    child: CircleAvatar(
                      radius: 56,
                      backgroundImage: pickedImage != null
                          ? FileImage(pickedImage!)
                          : (jobSeeker!['profile_picture'] != null &&
                                    jobSeeker!['profile_picture']
                                        .toString()
                                        .isNotEmpty
                                ? NetworkImage(jobSeeker!['profile_picture'])
                                : const AssetImage(
                                        'assets/image/default_profile.jpg',
                                      )
                                      as ImageProvider),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: pickImage,
                      icon: const Icon(Icons.photo_library),
                      label: const Text("เลือกภาพ"),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: pickedImage != null ? uploadImage : null,
                      icon: const Icon(Icons.upload_file),
                      label: const Text("อัปโหลด"),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  '${jobSeeker!['first_name']} ${jobSeeker!['last_name']}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  jobSeeker!['email'] ?? '-',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 28),
                Card(
                  elevation: 4,
                  color: const Color.fromARGB(255, 240, 247, 252),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader("ข้อมูลติดต่อ"),
                        _buildInfoRow(
                          Icons.phone,
                          'Phone',
                          jobSeeker!['phone'] ?? '-',
                        ),
                        _buildInfoRow(
                          Icons.location_on,
                          'Address',
                          jobSeeker!['address'] ?? '-',
                        ),
                        _buildInfoRow(
                          Icons.cake,
                          'Date of Birth',
                          jobSeeker!['date_of_birth'] ?? '-',
                        ),
                        const Divider(color: Colors.black26, height: 32),
                        _buildSectionHeader("สรุปข้อมูล"),
                        _buildInfoRow(
                          Icons.person_search,
                          'Summary',
                          jobSeeker!['summary'],
                        ),
                        const Divider(color: Colors.black26, height: 32),
                        _buildSectionHeader("การศึกษา"),
                        _buildInfoRow(
                          Icons.school,
                          'Education',
                          jobSeeker!['education'],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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

// ---------- EDIT PROFILE SCREEN ----------
class EditProfileScreen extends StatefulWidget {
  final int userId;
  final Map<String, dynamic> data;
  const EditProfileScreen({
    super.key,
    required this.userId,
    required this.data,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController firstNameCtrl;
  late TextEditingController lastNameCtrl;
  late TextEditingController phoneCtrl;
  late TextEditingController addressCtrl;
  late TextEditingController dobCtrl;
  late TextEditingController summaryCtrl;
  late TextEditingController educationCtrl;

  @override
  void initState() {
    super.initState();
    firstNameCtrl = TextEditingController(text: widget.data['first_name']);
    lastNameCtrl = TextEditingController(text: widget.data['last_name']);
    phoneCtrl = TextEditingController(text: widget.data['phone']);
    addressCtrl = TextEditingController(text: widget.data['address']);
    String dob = widget.data['date_of_birth'] ?? '';
    if (dob.contains(' ')) dob = dob.split(' ')[0];
    dobCtrl = TextEditingController(text: dob);
    summaryCtrl = TextEditingController(text: widget.data['summary']);
    educationCtrl = TextEditingController(text: widget.data['education']);
  }

  Future<void> _pickDate() async {
    DateTime? selected = await showDatePicker(
      context: context,
      initialDate: dobCtrl.text.isNotEmpty
          ? DateTime.parse(dobCtrl.text)
          : DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (selected != null) {
      dobCtrl.text =
          "${selected.year.toString().padLeft(4, '0')}-${selected.month.toString().padLeft(2, '0')}-${selected.day.toString().padLeft(2, '0')}";
      setState(() {});
    }
  }

  Future<void> _saveProfile() async {
    String sql = '''
      UPDATE JobSeekers SET first_name=?, last_name=?, phone=?, address=?, date_of_birth=?, summary=?, education=? WHERE job_seeker_id=?
    ''';
    int affected = await DatabaseHelper().execute(sql, [
      firstNameCtrl.text,
      lastNameCtrl.text,
      phoneCtrl.text,
      addressCtrl.text,
      dobCtrl.text,
      summaryCtrl.text,
      educationCtrl.text,
      widget.userId,
    ]);
    if (affected > 0) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('บันทึกข้อมูลไม่สำเร็จ')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('แก้ไขโปรไฟล์'),
        backgroundColor: Colors.blue.shade800,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: firstNameCtrl,
              decoration: const InputDecoration(labelText: "First Name"),
            ),
            TextField(
              controller: lastNameCtrl,
              decoration: const InputDecoration(labelText: "Last Name"),
            ),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: "Phone"),
            ),
            TextField(
              controller: addressCtrl,
              decoration: const InputDecoration(labelText: "Address"),
            ),
            TextField(
              controller: dobCtrl,
              readOnly: true,
              decoration: InputDecoration(
                labelText: "Date of Birth",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _pickDate,
                ),
              ),
            ),
            TextField(
              controller: summaryCtrl,
              decoration: const InputDecoration(labelText: "Summary"),
            ),
            TextField(
              controller: educationCtrl,
              decoration: const InputDecoration(labelText: "Education"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                padding: const EdgeInsets.symmetric(
                  horizontal: 50,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                "บันทึก",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
