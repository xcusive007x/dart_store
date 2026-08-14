import 'package:flutter/material.dart';
import 'app_drawer.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const routeName = '/';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('หน้าแรก')),
      drawer: const AppDrawer(currentRoute: routeName),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.storefront, size: 80, color: Colors.deepPurple),
            SizedBox(height: 16),
            Text(
              'ยินดีต้อนรับสู่ Flutter Store',
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}
