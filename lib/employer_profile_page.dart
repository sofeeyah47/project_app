import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'db.dart';

class EmployerProfileScreen extends StatefulWidget {
  final int employerId;
  const EmployerProfileScreen({super.key, required this.employerId});

  @override
  State<EmployerProfileScreen> createState() => _EmployerProfileScreenState();
}

class _EmployerProfileScreenState extends State<EmployerProfileScreen> {
  Map<String, dynamic>? employer;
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
      employer = await DatabaseHelper().getEmployerProfile(widget.employerId);

      if (employer != null) {
        employer!['company_description'] = blobToString(
          employer!['company_description'],
        );
        employer!['company_logo_url'] ??= ''; // ให้ default เป็นว่าง ถ้า null
      }
    } catch (e) {
      print("❌ Error fetching employer data: $e");
    }
    setState(() => isLoading = false);
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => pickedImage = File(image.path));
  }

  Future<void> uploadImage() async {
    if (pickedImage == null) return;

    final uri = Uri.parse(
      'https://std.mcs.psu.ac.th/6520310003/html/upload/upload_company_logo.php',
    );

    var request = http.MultipartRequest('POST', uri);

    // เพิ่มไฟล์
    request.files.add(
      await http.MultipartFile.fromPath('file', pickedImage!.path),
    );

    // ส่ง employer_id ด้วย
    request.fields['employer_id'] = widget.employerId.toString();

    try {
      var response = await request.send();

      if (response.statusCode == 200) {
        var respStr = await response.stream.bytesToString();
        var jsonResp = json.decode(respStr);

        if (jsonResp['success'] == true && jsonResp['url'] != null) {
          String url = jsonResp['url'];

          // อัปเดต state และฐานข้อมูล
          setState(() {
            employer!['company_logo_url'] = url;
            pickedImage = null;
          });

          await DatabaseHelper().execute(
            "UPDATE Employers SET company_logo_url=? WHERE employer_id=?",
            [url, widget.employerId],
          );

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('อัปโหลดโลโก้สำเร็จ!')));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'อัปโหลดล้มเหลว: ${jsonResp['msg'] ?? 'ไม่ทราบสาเหตุ'}',
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาด: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('โปรไฟล์ผู้จ้างงาน')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : employer == null
          ? const Center(child: Text('ไม่พบข้อมูลผู้จ้างงาน'))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.blue.shade700,
                    child: CircleAvatar(
                      radius: 56,
                      backgroundImage: pickedImage != null
                          ? FileImage(pickedImage!)
                          : (employer!['company_logo_url'] != null &&
                                    employer!['company_logo_url']!.isNotEmpty
                                ? NetworkImage(employer!['company_logo_url'])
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
                const SizedBox(height: 20),
                Text(
                  employer!['company_name'] ?? '-',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(employer!['company_description'] ?? '-'),
              ],
            ),
    );
  }
}
