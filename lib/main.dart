import 'package:flutter/material.dart';

import 'layout/home_page.dart';
import 'layout/products_page.dart';
import 'layout/cart_page.dart';
import 'layout/profile_page.dart';
import 'layout/settings_page.dart';
import 'layout/login_page.dart';
import 'layout/register_page.dart';
import 'layout/user_list_page.dart';

// จุดเริ่มต้นของแอป Flutter ทุกตัว ฟังก์ชัน main() จะถูกเรียกเป็นอันดับแรก
void main() {
  runApp(const MyApp());
}

// MyApp คือ widget รากของแอป (root widget) ครอบทุกหน้าไว้ด้วย MaterialApp
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Store',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // หน้าแรกที่จะแสดงเมื่อเปิดแอป (route เริ่มต้น)
      initialRoute: LoginPage.routeName,
      // ตาราง mapping ระหว่างชื่อ route (String) กับหน้าจอ (Widget)
      routes: {
        LoginPage.routeName: (context) => const LoginPage(),
        RegisterPage.routeName: (context) => const RegisterPage(),
        HomePage.routeName: (context) => const HomePage(),
        ProductsPage.routeName: (context) => const ProductsPage(),
        CartPage.routeName: (context) => const CartPage(),
        ProfilePage.routeName: (context) => const ProfilePage(),
        SettingsPage.routeName: (context) => const SettingsPage(),
        UserListPage.routeName: (context) => const UserListPage(),
      },
    );
  }
}
