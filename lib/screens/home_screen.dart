import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/item_card.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollCtrl = ScrollController();
  int _selectedCat = 0;

  @override
  Widget build(BuildContext context) {
    final app   = context.watch<AppProvider>();
    final cart  = context.watch<CartProvider>();
    final cs    = Theme.of(context).colorScheme;

    if (app.loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (app.error != null) {
      return Scaffold(body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.wifi_off, size: 64, color: Colors.white38),
          const SizedBox(height: 16),
          Text(app.error!, style: const TextStyle(color: Colors.white60)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () => app.loadApp(), child: const Text('Retry')),
        ]),
      ));
    }

    final r    = app.restaurant!;
    final cats = app.categories;

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollCtrl,
        slivers: [
          // Hero App Bar
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(r.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              background: Stack(fit: StackFit.expand, children: [
                if (r.heroImageUrl != null)
                  Image.network(r.heroImageUrl!, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: cs.secondary))
                else
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                        colors: [cs.secondary, cs.primary.withValues(alpha: 0.8)],
                      ),
                    ),
                  ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                    ),
                  ),
                ),
                if (r.tagline != null)
                  Positioned(bottom: 48, left: 16, right: 16,
                    child: Text(r.tagline!,
                        style: const TextStyle(color: Colors.white70, fontSize: 13))),
              ]),
            ),
            actions: [
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                    onPressed: () => Navigator.pushNamed(context, '/cart'),
                  ),
                  if (cart.itemCount > 0)
                    Positioned(top: 6, right: 6,
                      child: Container(
                        width: 18, height: 18,
                        decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                        child: Center(child: Text('${cart.itemCount}',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
                      )),
                ],
              ),
            ],
          ),

          // Featured strip
          if (app.featuredItems.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Text('⭐  Featured', style: TextStyle(color: Colors.white,
                      fontSize: 18, fontWeight: FontWeight.w700))),
                SizedBox(height: 170,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: app.featuredItems.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => FeaturedItemCard(item: app.featuredItems[i]),
                  ),
                ),
              ]),
            ),

          // Events Banner
          if (r.hasEvents)
            SliverToBoxAdapter(
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/events'),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [cs.primary, cs.secondary]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('🎤 Live Events & Open Mic', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                            SizedBox(height: 4),
                            Text('Discover upcoming nights & register to perform!', style: TextStyle(color: Colors.white70, fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                        child: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                      )
                    ],
                  ),
                ),
              ),
            ),

          // Category tabs
          if (cats.isNotEmpty)
            SliverPersistentHeader(
              pinned: true,
              delegate: _CategoryTabDelegate(
                cats: cats,
                selected: _selectedCat,
                onTap: (i) => setState(() => _selectedCat = i),
                color: cs.primary,
              ),
            ),

          // Items grid
          if (cats.isNotEmpty && _selectedCat < cats.length)
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, idx) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: MenuItemRow(item: cats[_selectedCat].items[idx]),
                  ),
                  childCount: cats[_selectedCat].items.length,
                ),
              ),
            ),

          if (cats.isEmpty || (cats.isNotEmpty && cats[_selectedCat < cats.length ? _selectedCat : 0].items.isEmpty))
            const SliverToBoxAdapter(
              child: Padding(padding: EdgeInsets.all(48),
                child: Center(child: Text('No items in this category',
                    style: TextStyle(color: Colors.white38)))),
            ),
        ],
      ),

      // Sticky cart bar
      bottomNavigationBar: cart.itemCount > 0 ? _CartBar(cart: cart, cs: cs) : null,
    );
  }
}

class _CartBar extends StatelessWidget {
  final CartProvider cart;
  final ColorScheme cs;
  const _CartBar({required this.cart, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cs.primary,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, '/cart'),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('${cart.itemCount} item${cart.itemCount > 1 ? 's' : ''}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('View Cart', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16))),
            Text('₹${cart.total.toStringAsFixed(0)}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ]),
        ),
      ),
    );
  }
}

class _CategoryTabDelegate extends SliverPersistentHeaderDelegate {
  final List cats;
  final int selected;
  final ValueChanged<int> onTap;
  final Color color;
  _CategoryTabDelegate({required this.cats, required this.selected, required this.onTap, required this.color});

  @override double get minExtent => 52;
  @override double get maxExtent => 52;
  @override bool shouldRebuild(_) => true;

  @override
  Widget build(context, _, __) => Container(
    color: const Color(0xFF0F0F1A),
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: cats.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) => GestureDetector(
        onTap: () => onTap(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: i == selected ? color : const Color(0xFF252535),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(cats[i].name,
              style: TextStyle(
                color: i == selected ? Colors.white : Colors.white60,
                fontWeight: i == selected ? FontWeight.w700 : FontWeight.w400,
              )),
        ),
      ),
    ),
  );
}
