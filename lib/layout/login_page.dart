import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'home_page.dart';
import 'register_page.dart';

// หน้าเข้าสู่ระบบ: รับอีเมล/รหัสผ่านจากผู้ใช้ แล้วยิง API เพื่อตรวจสอบสิทธิ์
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  // ชื่อ route ที่ใช้อ้างอิงตอนเรียก Navigator (ดูการลงทะเบียนที่ main.dart)
  static const routeName = '/login';

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // key ของ Form ใช้เรียก validate() เพื่อตรวจฟอร์มทั้งหมดในครั้งเดียว
  final _formKey = GlobalKey<FormState>();
  // controller ใช้อ่าน/ควบคุมข้อความในแต่ละ TextFormField
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // ใช้คุมสถานะระหว่างรอ API ตอบกลับ (โชว์ loading, ปิดปุ่มกันกดซ้ำ)
  bool _isLoading = false;
  // เก็บข้อความ error ไว้แสดงใต้ฟอร์มเมื่อ login ไม่สำเร็จ
  String? _errorMessage;

  @override
  void dispose() {
    // คืนหน่วยความจำของ controller ทุกครั้งที่ widget ถูกทำลาย ป้องกัน memory leak
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // POST: ส่ง email/password ไปตรวจสอบกับ API เพื่อเข้าสู่ระบบ
  Future<void> _login() async {
    // ตรวจฟอร์มก่อน ถ้ามี field ไหนไม่ผ่าน validator จะหยุดตรงนี้เลย
    if (!_formKey.currentState!.validate()) return;

    // เริ่มยิง API: เปิด loading และล้าง error เก่าทิ้ง
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await http.post(
        Uri.parse('$apiBase/auth/login'),
        headers: {'Content-Type': 'application/json'},
        // jsonEncode แปลง Map ให้เป็น JSON string เพื่อส่งไปเป็น body ของ request
        body: jsonEncode({
          'email': _emailController.text.trim(),
          'password': _passwordController.text,
        }),
      );

      // แปลง JSON string ที่ได้กลับมาให้เป็น Map เพื่อนำไปใช้งานต่อ
      final data = jsonDecode(res.body);

      // เช็คทั้ง HTTP status code (200) และ field 'status' ที่ API ส่งมาด้วย
      if (res.statusCode == 200 && data['status'] == 'ok') {
        final user = data['user'];
        // เก็บ token ไว้ใน AuthSession เพื่อใช้แนบไปกับ request หน้าอื่นๆ ที่ต้อง login ก่อน
        AuthSession.token = data['token'];
        // mounted เช็คว่า widget ยังอยู่บนหน้าจอไหม (กัน error กรณี async เสร็จช้าแต่ผู้ใช้ออกจากหน้าไปแล้ว)
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เข้าสู่ระบบสำเร็จ: ${user['firstname']}')),
        );
        // ไปหน้า Home และแทนที่หน้า Login เดิม เพื่อไม่ให้กดย้อนกลับมาหน้า Login ได้
        Navigator.pushReplacementNamed(context, HomePage.routeName);
      } else {
        setState(
          () => _errorMessage = data['message'] ?? 'เข้าสู่ระบบไม่สำเร็จ',
        );
      }
    } catch (e) {
      // ครอบคลุมกรณีเชื่อมต่อ API ไม่ได้ เช่น server ไม่ได้รัน
      setState(() => _errorMessage = 'เชื่อมต่อ API ไม่สำเร็จ: $e');
    } finally {
      // ไม่ว่าสำเร็จหรือ error ก็ต้องปิด loading เสมอ
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เข้าสู่ระบบ')),
      body: Center(
        // SingleChildScrollView กันจอเล็ก/คีย์บอร์ดเด้งแล้วเนื้อหาล้นจอ
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: ConstrainedBox(
              // จำกัดความกว้างสูงสุดของฟอร์ม ให้ดูดีทั้งบนมือถือและจอกว้าง
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.storefront,
                    size: 64,
                    color: Colors.deepPurple,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'อีเมล',
                      border: OutlineInputBorder(),
                    ),
                    // validator คืนค่า String = ข้อความ error, คืน null = ผ่าน
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'กรุณากรอกอีเมล' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    // obscureText ซ่อนตัวอักษรเป็นจุดๆ สำหรับรหัสผ่าน
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'รหัสผ่าน',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'กรุณากรอกรหัสผ่าน' : null,
                  ),
                  // แสดงข้อความ error เฉพาะตอนมีค่าเท่านั้น (conditional spread ...[])
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    // ปิดปุ่มระหว่างโหลด (onPressed: null = ปุ่มกดไม่ได้)
                    onPressed: _isLoading ? null : _login,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('เข้าสู่ระบบ'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    // pushNamed (ไม่ใช่ replace) เพราะอยากให้กดย้อนกลับมาหน้า login ได้
                    onPressed: () =>
                        Navigator.pushNamed(context, RegisterPage.routeName),
                    child: const Text('ยังไม่มีบัญชี? สมัครสมาชิก'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
