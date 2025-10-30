// lib/screens/product_detail.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../utils/constants.dart';

class ProductDetail extends StatefulWidget {
  final Product product;
  const ProductDetail({super.key, required this.product});

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  int qty = 1;
  String color = 'Black';
  final colors = ['Black', 'White', 'Blue', 'Gold'];

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: kPrimaryColor)),
      body: Column(
        children: [
          // big hero image
          SizedBox(
            height: 320,
            child: Hero(
              tag: 'product_${p.id}',
              child: CachedNetworkImage(imageUrl: p.imageUrl, fit: BoxFit.contain),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(p.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('\$${p.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryColor)),
                          const SizedBox(height: 6),
                          Row(children: [
                            Icon(Icons.star, color: Colors.amber, size: 18),
                            const SizedBox(width: 4),
                            Text(p.rating.toStringAsFixed(1), style: const TextStyle(color: kMutedText)),
                          ])
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(p.description, style: kSubtitleStyle),
                  const SizedBox(height: 14),
                  const Text('Color', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: colors.map((c) {
                      final sel = color == c;
                      return ChoiceChip(label: Text(c), selected: sel, selectedColor: kPrimaryColor, onSelected: (_) => setState(() => color = c));
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(children: [
                    IconButton(onPressed: () => setState(() { if (qty > 1) qty--; }), icon: const Icon(Icons.remove_circle_outline)),
                    Text(qty.toString(), style: const TextStyle(fontSize: 16)),
                    IconButton(onPressed: () => setState(() => qty++), icon: const Icon(Icons.add_circle_outline)),
                    const Spacer(),
                    Text('Total: \$${(p.price * qty).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                ]),
              ),
            ),
          ),
          SafeArea(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              child: Row(children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Provider.of<CartProvider>(context, listen: false).add(p, qty: qty, color: color);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart')));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor, padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: const Text('Add to Cart', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    // buy now = add to cart then go to cart
                    Provider.of<CartProvider>(context, listen: false).add(p, qty: qty, color: color);
                    Navigator.pushNamed(context, '/cart');
                  },
                  style: OutlinedButton.styleFrom(side: BorderSide(color: kPrimaryColor)),
                  child: const Text('Buy Now', style: TextStyle(color: kPrimaryColor)),
                )
              ]),
            ),
          )
        ],
      ),
    );
  }
}
