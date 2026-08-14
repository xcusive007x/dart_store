import 'package:flutter/material.dart';
import 'app_drawer.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  static const routeName = '/cart';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ตะกร้าสินค้า')),
      drawer: const AppDrawer(currentRoute: routeName),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: Colors.deepPurple,
            ),
            SizedBox(height: 16),
            Text('ตะกร้าของคุณว่างเปล่า', style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
