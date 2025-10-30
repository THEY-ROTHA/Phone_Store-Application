// lib/screens/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  static const routeName = '/cart';

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final nameCtl = TextEditingController();
  final phoneCtl = TextEditingController();
  final addressCtl = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    nameCtl.dispose();
    phoneCtl.dispose();
    addressCtl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cart is empty')));
      return;
    }

    // Use provided values or defaults if empty (so user does NOT HAVE to fill)
    final String name = nameCtl.text.trim().isEmpty ? 'Guest' : nameCtl.text.trim();
    final String phone = phoneCtl.text.trim(); // phone optional
    final String address = addressCtl.text.trim().isEmpty ? '-' : addressCtl.text.trim();

    final customer = {'name': name, 'phone': phone, 'address': address};
    final items = cart.items.map((it) => {
      'id': it.product.id,
      'name': it.product.name,
      'qty': it.qty,
      'price': it.product.price,
      'color': it.color ?? '',
    }).toList();

    setState(() => loading = true);
    final ok = await ApiService().checkout(customer: customer, items: items.cast<Map<String, dynamic>>(), total: cart.total);
    setState(() => loading = false);

    if (ok) {
      // success: clear cart and display success popup
      cart.clear();
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Order Success'),
          content: const Text('Your order was sent successfully. We will contact you soon.'),
          actions: [
            TextButton(onPressed: () {
              Navigator.of(context).pop(); // close dialog
              Navigator.of(context).pop(); // go back to home (optional)
            }, child: const Text('OK'))
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to send order. Try again later.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping'), // <- changed title from "My Cart" to "Shopping"
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: kPrimaryColor),
      ),
      body: Column(
        children: [
          // Order summary card
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Order Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (cart.items.isEmpty)
                      const Text('No items in cart')
                    else
                      Column(
                        children: cart.items.map((it) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: SizedBox(width: 56, child: Image.network(it.product.imageUrl, fit: BoxFit.cover)),
                            title: Text(it.product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text('Qty: ${it.qty}'),
                            trailing: Text('\$${(it.product.price * it.qty).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          );
                        }).toList(),
                      ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('\$${cart.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kPrimaryColor)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Shipping info (optional). User may leave empty — defaults will be used.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ListView(
                children: [
                  const SizedBox(height: 6),
                  const Text('Shipping Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(controller: nameCtl, decoration: const InputDecoration(labelText: 'Full name (optional)', filled: true, fillColor: Colors.white)),
                  const SizedBox(height: 8),
                  TextField(controller: phoneCtl, decoration: const InputDecoration(labelText: 'Phone (optional)', filled: true, fillColor: Colors.white)),
                  const SizedBox(height: 8),
                  TextField(controller: addressCtl, decoration: const InputDecoration(labelText: 'Address (optional)', filled: true, fillColor: Colors.white), maxLines: 2),
                ],
              ),
            ),
          ),

          // Place order area
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: loading ? null : _placeOrder,
                      style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor, padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Place Order', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
