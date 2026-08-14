import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.currentRoute});

  final String currentRoute;

  static const _items = [
    (route: '/', label: 'หน้าแรก', icon: Icons.home),
    (route: '/products', label: 'สินค้า', icon: Icons.storefront),
    (route: '/cart', label: 'ตะกร้าสินค้า', icon: Icons.shopping_cart),
    (route: '/users',label: 'ผู้ใช้',icon: Icons.people,),
    (route: '/profile', label: 'โปรไฟล์', icon: Icons.person),
    (route: '/settings', label: 'ตั้งค่า', icon: Icons.settings),
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.deepPurple),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                'Flutter Store',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
          ),
          for (final item in _items)
            ListTile(
              leading: Icon(item.icon),
              title: Text(item.label),
              selected: item.route == currentRoute,
              onTap: () {
                Navigator.pop(context);
                if (item.route != currentRoute) {
                  Navigator.pushReplacementNamed(context, item.route);
                }
              },
            ),
        ],
      ),
    );
  }
}
