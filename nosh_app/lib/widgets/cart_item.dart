import 'package:flutter/material.dart';
import '../models/product.dart';

class CartItemWidget extends StatelessWidget {
  final Product product;
  final VoidCallback onRemove;

  const CartItemWidget({super.key, required this.product, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: product.thumbnail.isNotEmpty
          ? Image.network(product.thumbnail, width: 48, height: 48, fit: BoxFit.cover)
          : const Icon(Icons.image_outlined),
      title: Text(product.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(product.price.isNotEmpty ? product.price : 'Price N/A'),
      trailing: IconButton(icon: const Icon(Icons.delete), onPressed: onRemove),
    );
  }
}
