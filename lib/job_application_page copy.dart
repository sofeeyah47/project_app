// import 'package:flutter/material.dart';
// import 'db.dart';
// import 'job_list_page.dart';
// import 'profile_page.dart';
// import 'settings_page.dart';
// import 'applied_jobs_screen.dart';

// class JobApplicationPage extends StatefulWidget {
//   final int jobId;
//   final int userId;

//   const JobApplicationPage({
//     super.key,
//     required this.jobId,
//     required this.userId,
//   });

//   @override
//   State<JobApplicationPage> createState() => _JobApplicationPageState();
// }

// class _JobApplicationPageState extends State<JobApplicationPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _intro = TextEditingController();
//   final TextEditingController _why = TextEditingController();
//   final TextEditingController _msg = TextEditingController();
//   bool _isSubmitting = false;
//   int _selectedIndex = 0;

//   Future<void> submitApplication() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _isSubmitting = true);

//     try {
//       final dbHelper = DatabaseHelper();
//       await dbHelper.execute(
//         """
//         INSERT INTO Applications 
//         (job_id, job_seeker_id, introduction, why_hire_me, message_to_employer, status, applied_at, updated_at) 
//         VALUES (?, ?, ?, ?, ?, ?, NOW(), NOW())
//         """,
//         [
//           widget.jobId,
//           widget.userId,
//           _intro.text,
//           _why.text,
//           _msg.text,
//           'Pending',
//         ],
//       );

//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("สมัครงานเรียบร้อย!")));

//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(
//           builder: (context) => HomeScreen(userId: widget.userId),
//         ),
//         (route) => false,
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("เกิดข้อผิดพลาด: $e")));
//     } finally {
//       setState(() => _isSubmitting = false);
//     }
//   }

//   void _onItemTapped(int index) {
//     if (index == _selectedIndex) return;
//     switch (index) {
//       case 0:
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => HomeScreen(userId: widget.userId),
//           ),
//         );
//         break;
//       case 1:
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => AppliedJobsScreen(userId: widget.userId),
//           ),
//         );
//         break;
//       case 2:
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => ProfileScreen(userId: widget.userId),
//           ),
//         );
//         break;
//       case 3:
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => SettingsScreen(userId: widget.userId),
//           ),
//         );
//         break;
//     }
//     setState(() {
//       _selectedIndex = index;
//     });
//   }

//   @override
//   void dispose() {
//     _intro.dispose();
//     _why.dispose();
//     _msg.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("ใบสมัครงาน"),
//         backgroundColor: Colors.orange,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               TextFormField(
//                 controller: _intro,
//                 decoration: const InputDecoration(labelText: "แนะนำตัวเอง"),
//                 validator: (v) =>
//                     v == null || v.isEmpty ? "กรุณากรอก Introduction" : null,
//               ),
//               const SizedBox(height: 10),
//               TextFormField(
//                 controller: _why,
//                 decoration: const InputDecoration(
//                   labelText: "ทำไมเราควรเลือกคุณ?",
//                 ),
//                 validator: (v) =>
//                     v == null || v.isEmpty ? "กรุณากรอก Why Hire Me" : null,
//               ),
//               const SizedBox(height: 10),
//               TextFormField(
//                 controller: _msg,
//                 decoration: const InputDecoration(
//                   labelText: "สิ่งที่อยากบอกนายจ้าง",
//                 ),
//                 validator: (v) =>
//                     v == null || v.isEmpty ? "กรุณากรอกข้อความ" : null,
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: _isSubmitting ? null : submitApplication,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange,
//                   minimumSize: const Size.fromHeight(50),
//                 ),
//                 child: Text(
//                   _isSubmitting ? "กำลังส่ง..." : "ส่งใบสมัครงาน",
//                   style: const TextStyle(fontSize: 18),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         selectedItemColor: Colors.orange,
//         unselectedItemColor: Colors.grey,
//         currentIndex: _selectedIndex,
//         onTap: _onItemTapped,
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
//           BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Applied'),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.settings),
//             label: 'Settings',
//           ),
//         ],
//       ),
//     );
//   }
// }
