import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/menu.dart';
import '../providers/cart_provider.dart';

// ── Featured card (horizontal scroll) ────────────────────────────
class FeaturedItemCard extends StatelessWidget {
  final MenuItem item;
  const FeaturedItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cs   = Theme.of(context).colorScheme;
    final cart = context.watch<CartProvider>();
    final qty  = cart.quantityOf(item.itemId);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showDetails(context, item),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 140,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E30),
            borderRadius: BorderRadius.circular(16),
            border: qty > 0 ? Border.all(color: cs.primary.withValues(alpha: 0.5)) : null,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: item.imageUrl != null
                  ? Image.network(item.imageUrl!, height: 90, width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(cs))
                  : _placeholder(cs),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(width: 8, height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.isVeg ? Colors.green : Colors.red)),
                  const SizedBox(width: 4),
                  Expanded(child: Text(item.name,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                      maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
                const SizedBox(height: 4),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('₹${item.price.toStringAsFixed(0)}',
                      style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                  _QuantityControl(item: item, qty: qty, compact: true),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _placeholder(ColorScheme cs) =>
      Container(height: 90, color: cs.primary.withValues(alpha: 0.1),
          child: Icon(Icons.fastfood, color: cs.primary.withValues(alpha: 0.3), size: 32));
}

// ── Menu item row (vertical list) ─────────────────────────────────
class MenuItemRow extends StatelessWidget {
  final MenuItem item;
  const MenuItemRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cs  = Theme.of(context).colorScheme;
    final cart = context.watch<CartProvider>();
    final qty  = cart.quantityOf(item.itemId);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showDetails(context, item),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E30),
            borderRadius: BorderRadius.circular(16),
            border: qty > 0 ? Border.all(color: cs.primary.withValues(alpha: 0.5)) : null,
          ),
          child: Row(children: [
            // Veg/non-veg indicator
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                border: Border.all(color: item.isVeg ? Colors.green : Colors.red),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Container(width: 8, height: 8,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: item.isVeg ? Colors.green : Colors.red)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                if (item.description != null) ...[
                  const SizedBox(height: 4),
                  Text(item.description!,
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: 6),
                Text('₹${item.price.toStringAsFixed(0)}',
                    style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800, fontSize: 16)),
              ]),
            ),
            const SizedBox(width: 12),
            // Image + qty controls stacked
            Column(children: [
              if (item.imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(item.imageUrl!, width: 72, height: 72, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                          width: 72, height: 72, color: cs.primary.withValues(alpha: 0.1),
                          child: Icon(Icons.fastfood, color: cs.primary.withValues(alpha: 0.4)))),
                ),
              const SizedBox(height: 6),
              _QuantityControl(item: item, qty: qty),
            ]),
          ]),
        ),
      ),
    );
  }
}

// ── Reusable +/- quantity control ─────────────────────────────────
class _QuantityControl extends StatelessWidget {
  final MenuItem item;
  final int qty;
  final bool compact;
  const _QuantityControl({required this.item, required this.qty, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final cs   = Theme.of(context).colorScheme;
    final sz   = compact ? 26.0 : 30.0;

    if (qty == 0) {
      return Material(
        color: cs.primary,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => cart.add(item),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14, vertical: compact ? 4 : 6),
            child: Text('ADD', style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700,
                fontSize: compact ? 11 : 13)),
          ),
        ),
      );
    }

    return Row(children: [
      Material(
        color: cs.primary,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: () => cart.remove(item),
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(width: sz, height: sz,
              child: const Icon(Icons.remove, color: Colors.white, size: 16)),
        ),
      ),
      SizedBox(width: compact ? 8 : 12,
        child: Text('$qty',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800,
                fontSize: compact ? 13 : 15)),
      ),
      Material(
        color: cs.primary,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: () => cart.add(item),
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(width: sz, height: sz,
              child: const Icon(Icons.add, color: Colors.white, size: 16)),
        ),
      ),
    ]);
  }
}

// ── Item detail bottom sheet ───────────────────────────────────────
void _showDetails(BuildContext context, MenuItem item) {
  final cs = Theme.of(context).colorScheme;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1E1E30),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => Consumer<CartProvider>(
      builder: (ctx, cart, _) {
        final qty = cart.quantityOf(item.itemId);
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (item.imageUrl != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: Image.network(item.imageUrl!, height: 200, width: double.infinity, fit: BoxFit.cover),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(width: 10, height: 10, margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(shape: BoxShape.circle,
                          color: item.isVeg ? Colors.green : Colors.red)),
                  Expanded(child: Text(item.name,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800))),
                  Text('₹${item.price.toStringAsFixed(0)}',
                      style: TextStyle(color: cs.primary, fontSize: 22, fontWeight: FontWeight.w800)),
                ]),
                if (item.description != null) ...[
                  const SizedBox(height: 8),
                  Text(item.description!,
                      style: const TextStyle(color: Colors.white60, fontSize: 14, height: 1.5)),
                ],
                const SizedBox(height: 20),
                _QuantityControl(item: item, qty: qty),
                const SizedBox(height: 12),
              ]),
            ),
          ]),
        );
      },
    ),
  );
}
