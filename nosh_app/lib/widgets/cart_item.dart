// lib/widgets/cart_item.dart
import 'package:flutter/material.dart';
import '../models/product.dart';

class CartItemWidget extends StatelessWidget {
  final Product product;
  final VoidCallback onRemove;

  const CartItemWidget({super.key, required this.product, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final thumb = product.thumbnail ?? '';
    return ListTile(
      leading: thumb.isNotEmpty
          ? Image.network(
              thumb,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined),
            )
          : const Icon(Icons.image_outlined),
      title: Text(product.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text((product.price != null && product.price!.isNotEmpty) ? product.price! : 'Price N/A'),
      trailing: IconButton(icon: const Icon(Icons.delete), onPressed: onRemove),
    );
  }
}
