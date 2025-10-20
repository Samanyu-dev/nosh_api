// lib/screens/product_list_screen.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class ProductListScreen extends StatefulWidget {
  final List<Product> products;
  const ProductListScreen({super.key, required this.products});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final List<Product> _selectedForCart = [];

  void _addToCart(Product p) {
    setState(() => _selectedForCart.add(p));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added "${p.title}" to cart')));
  }

  void _openUrl(Product p) async {
    final u = p.url;
    if (u.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No URL available')));
      return;
    }
    final uri = Uri.parse(u);
    if (!await canLaunchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot open link')));
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _checkoutMock() {
    // send back selected items to previous screen
    Navigator.of(context).pop(_selectedForCart);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          TextButton.icon(
            onPressed: _selectedForCart.isEmpty ? null : _checkoutMock,
            icon: const Icon(Icons.shopping_cart, color: Colors.white),
            label: Text('Cart (${_selectedForCart.length})', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: widget.products.length,
        itemBuilder: (context, i) {
          final p = widget.products[i];
          return ProductCard(
            product: p,
            onAdd: () => _addToCart(p),
            onOpen: () => _openUrl(p),
          );
        },
      ),
    );
  }
}
