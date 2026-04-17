import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isDelivery = true;
  final _addressCtrl = TextEditingController();
  final _notesCtrl   = TextEditingController();
  bool _placing = false;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.watch<AuthProvider>();
    final cs   = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: cart.isEmpty
          ? const Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.white24),
                SizedBox(height: 16),
                Text('Your cart is empty', style: TextStyle(color: Colors.white54, fontSize: 18)),
              ]),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Order type toggle
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF252535),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    Expanded(child: _TypeBtn('Delivery', Icons.delivery_dining, _isDelivery, () => setState(() => _isDelivery = true))),
                    Expanded(child: _TypeBtn('Dine In', Icons.table_restaurant, !_isDelivery, () => setState(() => _isDelivery = false))),
                  ]),
                ),
                const SizedBox(height: 20),

                // Items
                ...cart.items.map((ci) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E30),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(ci.item.name,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          Text('₹${ci.item.price.toStringAsFixed(0)} × ${ci.quantity}',
                              style: const TextStyle(color: Colors.white54, fontSize: 13)),
                        ]),
                      ),
                      Row(children: [
                        _CircleBtn(Icons.remove, () => context.read<CartProvider>().remove(ci.item)),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('${ci.quantity}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16))),
                        _CircleBtn(Icons.add, () => context.read<CartProvider>().add(ci.item)),
                      ]),
                      const SizedBox(width: 12),
                      Text('₹${ci.totalPrice.toStringAsFixed(0)}',
                          style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800, fontSize: 16)),
                    ]),
                  ),
                )),

                const SizedBox(height: 8),

                // Delivery address
                if (_isDelivery) ...[
                  TextField(
                    controller: _addressCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Delivery Address *',
                        hintText: 'House no, Street, City',
                        prefixIcon: Icon(Icons.location_on_outlined, color: Colors.white54)),
                    style: const TextStyle(color: Colors.white),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                ],

                TextField(
                  controller: _notesCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Special Instructions (optional)',
                      prefixIcon: Icon(Icons.note_outlined, color: Colors.white54)),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 20),

                // Bill summary
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E30),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(children: [
                    _BillRow('Subtotal', '₹${cart.subtotal.toStringAsFixed(2)}'),
                    _BillRow('GST (5%)', '₹${cart.tax.toStringAsFixed(2)}'),
                    if (_isDelivery) _BillRow('Delivery', '₹${cart.deliveryFee.toStringAsFixed(0)}'),
                    const Divider(color: Colors.white12, height: 20),
                    _BillRow('Total', '₹${(_isDelivery ? cart.total : cart.subtotal + cart.tax).toStringAsFixed(2)}',
                        bold: true, color: cs.primary),
                  ]),
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _placing ? null : () => _placeOrder(context, cart, auth),
                  child: _placing
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(auth.isLoggedIn ? 'Place Order' : 'Login to Order'),
                ),
                const SizedBox(height: 32),
              ],
            ),
    );
  }

  Future<void> _placeOrder(BuildContext ctx, CartProvider cart, AuthProvider auth) async {
    if (!auth.isLoggedIn) {
      Navigator.pushNamed(ctx, '/auth');
      return;
    }
    if (_isDelivery && _addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(content: Text('Please enter delivery address')));
      return;
    }
    setState(() => _placing = true);
    // Capture navigator & messenger before async gap
    final nav = Navigator.of(ctx);
    final messenger = ScaffoldMessenger.of(ctx);
    try {
      final order = await ApiService().placeOrder(
        items: cart.toOrderItems(),
        orderType: _isDelivery ? 'delivery' : 'dine_in',
        deliveryAddress: _isDelivery ? _addressCtrl.text.trim() : null,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      cart.clear();
      if (!mounted) return;
      nav.pushReplacementNamed('/track', arguments: order['order_id']);
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  void dispose() { _addressCtrl.dispose(); _notesCtrl.dispose(); super.dispose(); }
}

class _TypeBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _TypeBtn(this.label, this.icon, this.active, this.onTap);
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? cs.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: active ? Colors.white : Colors.white38, size: 18),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(
                color: active ? Colors.white : Colors.white38,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
          ]),
        ),
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleBtn(this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.primary,
    shape: const CircleBorder(),
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 28, height: 28,
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: 14),
      ),
    ),
  );
}

class _BillRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;
  const _BillRow(this.label, this.value, {this.bold = false, this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(
            color: bold ? Colors.white : Colors.white60,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
        Text(value, style: TextStyle(
            color: color ?? (bold ? Colors.white : Colors.white60),
            fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
            fontSize: bold ? 17 : 14)),
      ]),
  );
}
