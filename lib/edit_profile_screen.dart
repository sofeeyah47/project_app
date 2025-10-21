// import 'package:flutter/material.dart';
// import 'db.dart';

// class EditProfileScreen extends StatefulWidget {
//   final int userId;
//   final Map<String, dynamic> data;

//   const EditProfileScreen({
//     super.key,
//     required this.userId,
//     required this.data,
//   });

//   @override
//   State<EditProfileScreen> createState() => _EditProfileScreenState();
// }

// class _EditProfileScreenState extends State<EditProfileScreen> {
//   late TextEditingController firstNameCtrl;
//   late TextEditingController lastNameCtrl;
//   late TextEditingController phoneCtrl;
//   late TextEditingController addressCtrl;
//   late TextEditingController dobCtrl;
//   late TextEditingController summaryCtrl;
//   late TextEditingController educationCtrl;

//   @override
//   void initState() {
//     super.initState();
//     firstNameCtrl = TextEditingController(text: widget.data['first_name']);
//     lastNameCtrl = TextEditingController(text: widget.data['last_name']);
//     phoneCtrl = TextEditingController(text: widget.data['phone']);
//     addressCtrl = TextEditingController(text: widget.data['address']);
//     dobCtrl = TextEditingController(
//       text: widget.data['date_of_birth']?.toString().split(' ')[0] ?? '',
//     );
//     summaryCtrl = TextEditingController(text: widget.data['summary']);
//     educationCtrl = TextEditingController(text: widget.data['education']);
//   }

//   Future<void> _pickDate() async {
//     DateTime? selected = await showDatePicker(
//       context: context,
//       initialDate: dobCtrl.text.isNotEmpty
//           ? DateTime.parse(dobCtrl.text)
//           : DateTime(1990),
//       firstDate: DateTime(1900),
//       lastDate: DateTime.now(),
//     );
//     if (selected != null) {
//       dobCtrl.text =
//           "${selected.year.toString().padLeft(4, '0')}-${selected.month.toString().padLeft(2, '0')}-${selected.day.toString().padLeft(2, '0')}";
//       setState(() {});
//     }
//   }

//   Future<void> _saveProfile() async {
//     int affected = await DatabaseHelper().execute(
//       'UPDATE JobSeekers SET first_name=?, last_name=?, phone=?, address=?, date_of_birth=?, summary=?, education=? WHERE job_seeker_id=?',
//       [
//         firstNameCtrl.text,
//         lastNameCtrl.text,
//         phoneCtrl.text,
//         addressCtrl.text,
//         dobCtrl.text,
//         summaryCtrl.text,
//         educationCtrl.text,
//         widget.userId,
//       ],
//     );
//     if (affected > 0) {
//       Navigator.pop(context, true);
//     } else {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('บันทึกข้อมูลไม่สำเร็จ')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('แก้ไขโปรไฟล์')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             TextField(
//               controller: firstNameCtrl,
//               decoration: const InputDecoration(labelText: "First Name"),
//             ),
//             TextField(
//               controller: lastNameCtrl,
//               decoration: const InputDecoration(labelText: "Last Name"),
//             ),
//             TextField(
//               controller: phoneCtrl,
//               decoration: const InputDecoration(labelText: "Phone"),
//             ),
//             TextField(
//               controller: addressCtrl,
//               decoration: const InputDecoration(labelText: "Address"),
//             ),
//             TextField(
//               controller: dobCtrl,
//               readOnly: true,
//               decoration: InputDecoration(
//                 labelText: "Date of Birth",
//                 suffixIcon: IconButton(
//                   icon: const Icon(Icons.calendar_today),
//                   onPressed: _pickDate,
//                 ),
//               ),
//             ),
//             TextField(
//               controller: summaryCtrl,
//               decoration: const InputDecoration(labelText: "Summary"),
//             ),
//             TextField(
//               controller: educationCtrl,
//               decoration: const InputDecoration(labelText: "Education"),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: _saveProfile,
//               child: const Text("บันทึก"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
