import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;
  final VoidCallback? onOpen;

  const ProductCard({super.key, required this.product, required this.onAdd, this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: ListTile(
        leading: product.thumbnail.isNotEmpty
            ? Image.network(product.thumbnail, width: 64, height: 64, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image))
            : const SizedBox(width: 64, child: Icon(Icons.image)),
        title: Text(product.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text('${product.price.isNotEmpty ? product.price : 'Price N/A'}\n${product.availability}'),
        isThreeLine: true,
        trailing: IconButton(icon: const Icon(Icons.add_shopping_cart), onPressed: onAdd),
        onTap: onOpen,
      ),
    );
  }
}
