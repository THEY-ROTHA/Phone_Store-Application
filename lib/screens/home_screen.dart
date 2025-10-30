// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../providers/cart_provider.dart';
import '../utils/constants.dart';
import 'product_detail.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService api = ApiService();
  List<Product> products = [];
  List<Product> filtered = [];
  bool loading = true;
  String search = '';
  String category = 'All';
  final categories = ['All', 'iPhone', 'Android', 'Budget'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final data = await api.getProducts();
      products = data;
      _applyFilter();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading products: $e')));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _applyFilter() {
    final q = search.toLowerCase().trim();
    List<Product> temp = products;

    // Category heuristics:
    if (category == 'iPhone') {
      temp = temp.where((p) => p.name.toLowerCase().contains('iphone')).toList();
    } else if (category == 'Android') {
      // Basic match for popular android brands
      temp = temp.where((p) {
        final n = p.name.toLowerCase();
        return n.contains('samsung') || n.contains('galaxy') || n.contains('oneplus') || n.contains('pixel') || n.contains('xiaomi') || n.contains('android');
      }).toList();
    } else if (category == 'Budget') {
      // budget: price < 500 (you can tune threshold)
      temp = temp.where((p) => p.price < 500).toList();
    }

    if (q.isNotEmpty) {
      temp = temp.where((p) => p.name.toLowerCase().contains(q) || p.description.toLowerCase().contains(q)).toList();
    }

    setState(() => filtered = temp);
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: const SizedBox.shrink(),
        title: const Text('Discover', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            icon: const Icon(Icons.person_outline, color: kPrimaryColor),
          ),
          IconButton(onPressed: () => Navigator.pushNamed(context, '/cart'), icon: const Icon(Icons.shopping_cart_outlined, color: kPrimaryColor)),
        ],
      ),
      body: Column(
        children: [
          // Search + refresh
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: TextField(
                      onChanged: (v) { search = v; _applyFilter(); },
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search phones, brands...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: kPrimaryColor,
                  borderRadius: BorderRadius.circular(12),
                  child: IconButton(
                    onPressed: () => _load(),
                    icon: const Icon(Icons.refresh, color: Colors.white),
                  ),
                )
              ],
            ),
          ),

          // Categories
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemBuilder: (c, i) {
                final cat = categories[i];
                final sel = cat == category;
                return ChoiceChip(
                  label: Text(cat),
                  selected: sel,
                  onSelected: (_) { setState(() => category = cat); _applyFilter(); },
                  selectedColor: kPrimaryColor,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(color: sel ? Colors.white : kPrimaryColor),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: categories.length,
            ),
          ),

          // Grid
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : Padding(
              padding: const EdgeInsets.all(12.0),
              child: filtered.isEmpty
                  ? const Center(child: Text('No products found'))
                  : GridView.builder(
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.66, mainAxisSpacing: 12, crossAxisSpacing: 12),
                itemBuilder: (context, i) {
                  final p = filtered[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetail(product: p))),
                    child: Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                              child: p.imageUrl.isNotEmpty
                                  ? CachedNetworkImage(
                                imageUrl: p.imageUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                placeholder: (c, s) => const Center(child: CircularProgressIndicator()),
                                errorWidget: (c, s, e) => const Center(child: Icon(Icons.broken_image)),
                              )
                                  : const Center(child: Icon(Icons.phone_android, size: 36)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text('\$${p.price.toStringAsFixed(2)}', style: const TextStyle(color: kPrimaryColor, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Provider.of<CartProvider>(context, listen: false).add(p, qty: 1, color: 'Default');
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart')));
                                      },
                                      icon: const Icon(Icons.add_shopping_cart, size: 16),
                                      label: const Text('Add'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: kPrimaryColor,
                                        minimumSize: const Size(60, 34),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPrimaryColor,
        onPressed: () => Navigator.pushNamed(context, '/cart'),
        icon: const Icon(Icons.shopping_bag),
        label: Text('Cart (${cart.items.length})'),
      ),
    );
  }
}
