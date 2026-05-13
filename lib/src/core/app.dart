import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_page.dart';
import '../features/auth/onboarding_page.dart';
import '../features/auth/reset_password_page.dart';
import '../features/cart/cart_page.dart';
import '../features/home/home_page.dart';
import '../features/messaging/messages_page.dart';
import '../features/notifications/notification_page.dart';
import '../features/orders/orders_page.dart';
import '../features/orders/payment_page.dart';
import '../features/orders/tracking_page.dart';
import '../features/profile/profile_page.dart';
import '../features/services/service_detail_page.dart';
import '../features/services/services_page.dart';
import '../widgets/main_scaffold.dart';

class HighestWashApp extends StatelessWidget {
  const HighestWashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Highest Wash',
      theme: ThemeData(
        brightness: Brightness.light,
        colorSchemeSeed: const Color(0xFF3B82F6),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, __) => const OnboardingPage()),
    ShellRoute(
      builder: (_, __, child) => MainScaffold(child: child),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomePage()),
        GoRoute(path: '/services', builder: (_, __) => const ServicesPage()),
        GoRoute(path: '/orders', builder: (_, __) => const OrdersPage()),
        GoRoute(path: '/messages', builder: (_, __) => const MessagesPage()),
        GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
      ],
    ),
    GoRoute(path: '/auth', builder: (_, __) => const AuthPage()),
    GoRoute(path: '/reset-password', builder: (_, __) => const ResetPasswordPage()),
    GoRoute(path: '/cart', builder: (_, __) => const CartPage()),
    GoRoute(path: '/notifications', builder: (_, __) => const NotificationPage()),
    GoRoute(path: '/service/:id', builder: (_, s) => ServiceDetailPage(serviceId: s.pathParameters['id']!)),
    GoRoute(path: '/payment/:orderId', builder: (_, s) => PaymentPage(orderId: s.pathParameters['orderId']!)),
    GoRoute(path: '/track/:orderId', builder: (_, s) => TrackingPage(orderId: s.pathParameters['orderId']!)),
  ],
);
