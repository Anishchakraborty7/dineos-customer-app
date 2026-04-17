import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/order.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});
  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  Order? _order;
  Timer? _timer;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _load());
  }

  Future<void> _load() async {
    try {
      final data = await ApiService().trackOrder(widget.orderId);
      if (mounted) setState(() { _order = Order.fromJson(data); _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Track Order')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _order == null
              ? const Center(child: Text('Order not found', style: TextStyle(color: Colors.white54)))
              : _buildTracker(cs),
    );
  }

  Widget _buildTracker(ColorScheme cs) {
    final o = _order!;
    final steps = [
      ('Order Placed',     Icons.receipt_long_outlined),
      ('Confirmed',        Icons.check_circle_outline),
      ('Being Prepared',   Icons.soup_kitchen_outlined),
      ('Ready',            Icons.done_all),
      ('Out for Delivery', Icons.delivery_dining_outlined),
      ('Delivered',        Icons.home_outlined),
    ];
    final currentStep = o.statusStep;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        // Order number
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E30),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(children: [
            Text('Order #${o.orderNumber}',
                style: const TextStyle(color: Colors.white, fontSize: 24,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: o.isCancelled ? Colors.red.withValues(alpha: 0.2) : cs.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(o.statusLabel,
                  style: TextStyle(
                    color: o.isCancelled ? Colors.red : cs.primary,
                    fontWeight: FontWeight.w700,
                  )),
            ),
            if (o.estimatedTime != null && o.isActive) ...[
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.timer_outlined, color: Colors.white54, size: 16),
                const SizedBox(width: 6),
                Text('Est. ${o.estimatedTime} minutes',
                    style: const TextStyle(color: Colors.white54)),
              ]),
            ],
          ]),
        ),
        const SizedBox(height: 32),

        // Step tracker
        if (!o.isCancelled)
          Column(children: List.generate(steps.length, (i) {
            final done   = i <= currentStep;
            final active = i == currentStep;
            final isLast = i == steps.length - 1;
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Column(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? cs.primary : const Color(0xFF252535),
                    border: active ? Border.all(color: cs.primary, width: 3) : null,
                  ),
                  child: Icon(steps[i].$2,
                      color: done ? Colors.white : Colors.white24, size: 18),
                ),
                if (!isLast) Container(
                  width: 2, height: 36,
                  color: done ? cs.primary : const Color(0xFF252535),
                ),
              ]),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(steps[i].$1,
                      style: TextStyle(
                        color: done ? Colors.white : Colors.white38,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                        fontSize: active ? 16 : 14,
                      )),
                ),
              ),
            ]);
          })),

        const SizedBox(height: 32),

        // Total
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E30),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Total Paid', style: TextStyle(color: Colors.white60)),
            Text('₹${o.totalAmount.toStringAsFixed(0)}',
                style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800, fontSize: 20)),
          ]),
        ),
      ]),
    );
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }
}
