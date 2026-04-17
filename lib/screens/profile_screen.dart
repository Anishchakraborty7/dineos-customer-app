import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/order.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Order> _orders = [];
  bool _ordersLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOrders());
  }

  Future<void> _loadOrders() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) return;
    setState(() => _ordersLoading = true);
    try {
      final list = await ApiService().getMyOrders();
      setState(() => _orders = list.map((o) => Order.fromJson(o)).toList());
    } catch (_) {}
    finally { setState(() => _ordersLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cs   = Theme.of(context).colorScheme;

    if (!auth.isLoggedIn) {
      return Scaffold(
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.person_outline, size: 80, color: cs.primary.withValues(alpha: 0.5)),
            const SizedBox(height: 20),
            const Text('Login to see your orders & profile',
                style: TextStyle(color: Colors.white54, fontSize: 16)),
            const SizedBox(height: 24),
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/auth', arguments: 'login'),
                child: const Text('Login / Sign Up'),
              ),
            ),
          ]),
        ),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await auth.refreshProfile();
          await _loadOrders();
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 160,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(auth.customerName,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [cs.secondary, cs.primary],
                    ),
                  ),
                  child: Center(child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: Text(
                      auth.customerName.isNotEmpty ? auth.customerName[0].toUpperCase() : 'U',
                      style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800),
                    ),
                  )),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: () async {
                    await auth.logout();
                    if (mounted) setState(() => _orders = []);
                  },
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Info card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E30), borderRadius: BorderRadius.circular(16)),
                    child: Column(children: [
                      _InfoRow(Icons.phone_outlined, auth.customer?['phone'] ?? '—'),
                      if (auth.customer?['email'] != null)
                        _InfoRow(Icons.email_outlined, auth.customer!['email']),
                      if (auth.customer?['address'] != null)
                        _InfoRow(Icons.location_on_outlined, auth.customer!['address']),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  // Orders section
                  const Text('My Orders',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                ]),
              ),
            ),

            if (_ordersLoading)
              const SliverToBoxAdapter(
                child: Center(child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ))),

            if (!_ordersLoading && _orders.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(padding: EdgeInsets.all(32),
                  child: Center(child: Text('No orders yet',
                      style: TextStyle(color: Colors.white38))))),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _OrderTile(order: _orders[i]),
                  childCount: _orders.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon; final String text;
  const _InfoRow(this.icon, this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      Icon(icon, color: Colors.white54, size: 18),
      const SizedBox(width: 12),
      Text(text, style: const TextStyle(color: Colors.white70)),
    ]),
  );
}

class _OrderTile extends StatelessWidget {
  final Order order;
  const _OrderTile({required this.order});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/track', arguments: order.orderId),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E30), borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Container(width: 44, height: 44,
            decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Center(child: Icon(Icons.receipt_long_outlined, color: cs.primary, size: 20))),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Order #${order.orderNumber}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            Text('₹${order.totalAmount.toStringAsFixed(0)} · ${order.orderType.replaceAll('_', ' ')}',
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: order.isDelivered ? Colors.green.withValues(alpha: 0.2)
                  : order.isCancelled ? Colors.red.withValues(alpha: 0.2)
                  : cs.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(order.statusLabel,
                style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: order.isDelivered ? Colors.green
                      : order.isCancelled ? Colors.red : cs.primary,
                )),
          ),
        ]),
      ),
    );
  }
}
