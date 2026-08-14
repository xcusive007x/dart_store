import 'package:flutter/material.dart';
import 'app_drawer.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const routeName = '/settings';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ตั้งค่า')),
      drawer: const AppDrawer(currentRoute: routeName),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('การแจ้งเตือน'),
          ),
          ListTile(leading: Icon(Icons.language_outlined), title: Text('ภาษา')),
          ListTile(leading: Icon(Icons.dark_mode_outlined), title: Text('ธีม')),
          ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('ความเป็นส่วนตัว'),
          ),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('เกี่ยวกับแอป'),
          ),
        ],
      ),
    );
  }
}
