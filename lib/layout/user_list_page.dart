import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'app_drawer.dart';

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  static const routeName = '/users';

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  List<dynamic> _users = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  // --- GET: ดึงรายการผู้ใช้ ---
  Future<List<dynamic>> getUsers() async {
    final res = await http
        .get(Uri.parse('$apiBase/users'), headers: AuthSession.authHeaders)
        .timeout(const Duration(seconds: 10));

    if (res.statusCode == 200) {
      return jsonDecode(res.body) as List<dynamic>;
    }

    throw Exception('โหลดผู้ใช้ไม่สำเร็จ (${res.statusCode})');
  }

  // --- POST: สร้างผู้ใช้ ---
  Future<Map<String, dynamic>> addUser(
    String name,
    String email,
    String password,
  ) async {
    final res = await http.post(
      Uri.parse('$apiBase/users'),
      headers: {'Content-Type': 'application/json', ...AuthSession.authHeaders},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (res.statusCode == 201) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }

    throw Exception('สร้างไม่สำเร็จ (${res.statusCode})');
  }

  // --- PUT: แก้ไขข้อมูลผู้ใช้ (ส่งครบทั้ง name, email, password) ---
  Future<bool> updateUser(
    int id,
    String name,
    String email,
    String password,
  ) async {
    final res = await http.put(
      Uri.parse('$apiBase/users/$id'),
      headers: {'Content-Type': 'application/json', ...AuthSession.authHeaders},
      body: jsonEncode({
        'id': id,
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    if (res.statusCode == 200) return true;

    throw Exception('แก้ไขไม่สำเร็จ (${res.statusCode})');
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final usersData = await getUsers();
      setState(() {
        _users = usersData;
      });
    } catch (e) {
      setState(() => _errorMessage = 'เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Dialog สำหรับกรอกข้อมูลสร้างผู้ใช้ใหม่ (POST)
  void _showAddUserDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('POST สร้างผู้ใช้ใหม่'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'ชื่อ-นามสกุล'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'อีเมล'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'รหัสผ่าน'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final email = emailController.text.trim();
              final password = passwordController.text.trim();

              if (name.isEmpty || email.isEmpty || password.isEmpty) return;

              Navigator.pop(context);

              try {
                final result = await addUser(name, email, password);

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('สร้างสำเร็จ! ID: ${result['id']}'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
                _loadUsers();
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('เกิดข้อผิดพลาด: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('บันทึก (POST)'),
          ),
        ],
      ),
    );
  }

  // Dialog สำหรับแก้ไขผู้ใช้ (PUT - แก้ได้ทั้ง ชื่อ, อีเมล, รหัสผ่าน)
  void _showEditUserDialog(Map<String, dynamic> user) {
    final currentName =
        '${user['firstname'] ?? user['name'] ?? ''} ${user['lastname'] ?? ''}'
            .trim();
    final currentEmail = user['email'] ?? '';

    final nameController = TextEditingController(text: currentName);
    final emailController = TextEditingController(text: currentEmail);
    final passwordController = TextEditingController(); // ช่องใส่รหัสผ่านใหม่

    final userId = user['id'] is int
        ? user['id']
        : int.parse(user['id'].toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('PUT แก้ไขผู้ใช้ (ID: $userId)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'ชื่อ-นามสกุล'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'อีเมล'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'รหัสผ่านใหม่ (เว้นว่างไว้หากไม่ต้องการเปลี่ยน)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              final newEmail = emailController.text.trim();
              final newPassword = passwordController.text.trim();

              if (newName.isEmpty || newEmail.isEmpty) return;

              Navigator.pop(context);

              try {
                // เรียกใช้ updateUser ส่งค่าใหม่ทั้งหมดไป
                final success = await updateUser(
                  userId,
                  newName,
                  newEmail,
                  newPassword,
                );

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('แก้ไขข้อมูลสำเร็จ!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadUsers();
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('เกิดข้อผิดพลาด: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('บันทึก (PUT)'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายชื่อผู้ใช้'),
        actions: [
          IconButton(
            onPressed: _loadUsers,
            icon: const Icon(Icons.refresh),
            tooltip: 'โหลดใหม่ (GET)',
          ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: UserListPage.routeName),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddUserDialog,
        icon: const Icon(Icons.add),
        label: const Text('สร้างผู้ใช้'),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(
        child: Text(
          _errorMessage!,
          style: const TextStyle(color: Colors.red, fontSize: 16),
        ),
      );
    }
    if (_users.isEmpty) {
      return const Center(child: Text('ไม่มีรายชื่อผู้ใช้'));
    }

    return ListView.builder(
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final user = _users[index] as Map<String, dynamic>;
        final name =
            '${user['firstname'] ?? user['name'] ?? ''} ${user['lastname'] ?? ''}'
                .trim();

        return ListTile(
          leading: const CircleAvatar(
            backgroundColor: Colors.deepPurple,
            child: Icon(Icons.person, color: Colors.white),
          ),
          title: Text(name.isEmpty ? 'ไม่ระบุชื่อ' : name),
          subtitle: Text(user['email'] ?? 'ไม่มีอีเมล'),
          trailing: IconButton(
            icon: const Icon(Icons.edit, color: Colors.orange),
            onPressed: () => _showEditUserDialog(user),
            tooltip: 'แก้ไขผู้ใช้ (PUT)',
          ),
        );
      },
    );
  }
}
