import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'app_drawer.dart';

// หน้าแสดงรายการสินค้า พร้อมตัวอย่างการเรียก API ครบ 3 method: GET, PUT, DELETE
// (POST สำหรับ login/register ดูตัวอย่างได้ที่ login_page.dart / register_page.dart)
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  static const routeName = '/products';

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  // เก็บผลลัพธ์ที่ได้จาก GET ไว้แสดงเป็นรายการ
  List<dynamic> _products = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // โหลดข้อมูลสินค้าทันทีที่หน้านี้ถูกสร้างขึ้นครั้งแรก
    _loadProducts();
  }

  // GET: อ่านรายการสินค้าทั้งหมด
  // endpoint นี้ต้อง login ก่อน (ต้องแนบ Authorization: Bearer <token>)
  // ไม่งั้น API จะตอบ 401 Unauthorized กลับมา
  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await http.get(
        Uri.parse('$apiBase/products'),
        // AuthSession.authHeaders แนบ token ที่ได้จากตอน login ไปด้วยอัตโนมัติ
        headers: AuthSession.authHeaders,
      );

      if (res.statusCode == 200) {
        // ผลลัพธ์เป็น JSON array ของสินค้า แปลงแล้วเก็บลง state เพื่อ rebuild UI
        setState(() => _products = jsonDecode(res.body));
      } else {
        setState(
          () => _errorMessage = 'โหลดสินค้าไม่สำเร็จ (${res.statusCode})',
        );
      }
    } catch (e) {
      setState(() => _errorMessage = 'เชื่อมต่อ API ไม่สำเร็จ: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // PUT: แก้ไขข้อมูลเดิม เช่น เพิ่มจำนวนสต๊อกทีละ 1
  // ตัวอย่างนี้ส่งเฉพาะ field ที่จำเป็น backend จะดึงค่าเดิมของ field ที่ไม่ได้ส่งมา
  // มาใช้แทนให้เอง (ดูเหตุผลเพิ่มเติมที่ serverapi/controllers/productController.ts)
  Future<void> _increaseStock(Map<String, dynamic> product) async {
    final put = await http.put(
      Uri.parse('$apiBase/products/${product['id']}'),
      headers: AuthSession.authHeaders,
      body: jsonEncode({
        'name': product['name'],
        'description': product['description'],
        'barcode': product['barcode'],
        'image': product['image'],
        'price': product['price'],
        'stock': (product['stock'] as int) + 1,
        'category_id': product['category_id'],
        'user_id': product['user_id'],
        'status_id': product['status_id'],
      }),
    );

    if (!mounted) return;

    if (put.statusCode == 200) {
      // คาดหวัง 200
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('แก้ไขสินค้าสำเร็จ')));
      // โหลดรายการใหม่เพื่อให้ UI แสดงค่าล่าสุดจาก server
      _loadProducts();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('แก้ไขไม่สำเร็จ (${put.statusCode})')),
      );
    }
  }

  // DELETE: ลบข้อมูลสินค้าออกจากระบบด้วย id
  Future<void> _deleteProduct(int id) async {
    final del = await http.delete(
      Uri.parse('$apiBase/products/$id'),
      headers: AuthSession.authHeaders,
    );

    if (!mounted) return;

    if (del.statusCode != 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ลบไม่สำเร็จ (${del.statusCode})')),
      );
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('ลบสินค้าสำเร็จ')));
    _loadProducts();
  }

  // เปิด dialog ถามยืนยันก่อนลบจริง กันการกดลบพลาด (การลบย้อนกลับไม่ได้)
  Future<void> _confirmDelete(Map<String, dynamic> product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: Text('ต้องการลบ "${product['name']}" ใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ลบ', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    // เรียก DELETE จริงก็ต่อเมื่อผู้ใช้กดยืนยัน (true) เท่านั้น
    if (confirmed == true) {
      await _deleteProduct(product['id'] as int);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('สินค้า'),
        actions: [
          // ปุ่มรีเฟรช เรียก GET ใหม่อีกครั้งด้วยมือ
          IconButton(
            onPressed: _loadProducts,
            icon: const Icon(Icons.refresh),
            tooltip: 'โหลดใหม่ (GET)',
          ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: ProductsPage.routeName),
      body: _buildBody(),
    );
  }

  // แยกฟังก์ชันสร้าง body ออกมา เพื่อสลับแสดงผลตามสถานะ: กำลังโหลด / error / รายการสินค้า
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!));
    }
    return ListView.builder(
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index] as Map<String, dynamic>;
        return ListTile(
          leading: const Icon(Icons.shopping_bag_outlined),
          title: Text(product['name'] ?? ''),
          subtitle: Text('สต๊อก: ${product['stock']}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('฿${product['price']}'),
              // ปุ่มนี้คือตัวอย่างเรียก PUT
              IconButton(
                icon: const Icon(Icons.add_box_outlined),
                tooltip: 'เพิ่มสต๊อก +1 (PUT)',
                onPressed: () => _increaseStock(product),
              ),
              // ปุ่มนี้คือตัวอย่างเรียก DELETE
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'ลบสินค้า (DELETE)',
                onPressed: () => _confirmDelete(product),
              ),
            ],
          ),
        );
      },
    );
  }
}
