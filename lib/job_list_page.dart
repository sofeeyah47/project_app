import 'package:flutter/material.dart';

class JobListPage extends StatelessWidget {
  const JobListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('รายการตำแหน่งงาน')),
      body: const Center(
        child: Text('ล็อกอินสำเร็จ!', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
