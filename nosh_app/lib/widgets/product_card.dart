// lib/widgets/product_card.dart
import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;
  final VoidCallback? onOpen;

  const ProductCard({super.key, required this.product, required this.onAdd, this.onOpen});

  @override
  Widget build(BuildContext context) {
    final thumb = product.thumbnail ?? '';
    final availability = product.availability ?? '';
    final price = product.price ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: ListTile(
        leading: thumb.isNotEmpty
            ? Image.network(
                thumb,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.image),
              )
            : const SizedBox(width: 64, child: Icon(Icons.image)),
        title: Text(product.title ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text('${price.isNotEmpty ? price : 'Price N/A'}\n${availability.isNotEmpty ? availability : ''}'),
        isThreeLine: true,
        trailing: IconButton(icon: const Icon(Icons.add_shopping_cart), onPressed: onAdd),
        onTap: onOpen,
      ),
    );
  }
}
