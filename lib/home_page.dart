import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('หน้าหลัก')),
      body: const Center(
        child: Text('นี่คือหน้า 2 แล้ว', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
