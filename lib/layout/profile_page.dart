import 'package:flutter/material.dart';
import 'app_drawer.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const routeName = '/profile';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('โปรไฟล์')),
      drawer: const AppDrawer(currentRoute: routeName),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(radius: 48, child: Icon(Icons.person, size: 48)),
            SizedBox(height: 16),
            Text('ชื่อผู้ใช้', style: TextStyle(fontSize: 20)),
            Text('user@example.com', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
