import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';
import 'config/app_config.dart';

import 'providers/app_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/order_tracking_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reservation_screen.dart';
import 'screens/events_screen.dart';

void main() {
  usePathUrlStrategy();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const DineOSApp(),
    ),
  );
}

class DineOSApp extends StatelessWidget {
  const DineOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appTheme = context.watch<AppProvider>().theme;
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: appTheme.themeData,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':     return _fade(const SplashScreen(), settings);
          case '/home': return _slide(const MainShell(), settings);
          case '/cart': return _slide(const CartScreen(), settings);
          case '/auth': return _slide(const AuthScreen(), settings);
          case '/reservation': return _slide(const ReservationScreen(), settings);
          case '/events': return _slide(const EventsScreen(), settings);
          case '/track':
            final orderId = settings.arguments as String? ?? '';
            return _slide(OrderTrackingScreen(orderId: orderId), settings);
          default:
            return _fade(const MainShell(), settings);
        }
      },
    );
  }

  PageRoute _fade(Widget page, RouteSettings s) => PageRouteBuilder(
    settings: s,
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
    transitionDuration: const Duration(milliseconds: 300),
  );

  PageRoute _slide(Widget page, RouteSettings s) => PageRouteBuilder(
    settings: s,
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, a, __, c) => SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
      child: c,
    ),
    transitionDuration: const Duration(milliseconds: 350),
  );
}

// ── Bottom Navigation Shell ────────────────────────────────────────
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  final _pages = const [
    HomeScreen(),
    ReservationScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cs   = Theme.of(context).colorScheme;
    final cart = context.watch<CartProvider>();
    final app  = context.watch<AppProvider>();

    return Scaffold(
      body: IndexedStack(index: _tab, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A2E),
          border: Border(top: BorderSide(color: Colors.white10)),
        ),
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
          backgroundColor: Colors.transparent,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
                icon: Icon(Icons.restaurant_menu_outlined),
                activeIcon: Icon(Icons.restaurant_menu),
                label: 'Menu'),
            BottomNavigationBarItem(
              icon: Icon(app.restaurant?.hasReservations == true
                  ? Icons.event_seat_outlined : Icons.event_seat,
                  color: app.restaurant?.hasReservations == true ? null : Colors.white24),
              activeIcon: const Icon(Icons.event_seat),
              label: 'Reserve',
            ),
            BottomNavigationBarItem(
              icon: Stack(clipBehavior: Clip.none, children: [
                const Icon(Icons.person_outline),
                if (cart.itemCount > 0)
                  Positioned(top: -4, right: -4,
                    child: Container(
                      width: 16, height: 16,
                      decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                      child: Center(child: Text('${cart.itemCount}',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700))),
                    )),
              ]),
              activeIcon: const Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
