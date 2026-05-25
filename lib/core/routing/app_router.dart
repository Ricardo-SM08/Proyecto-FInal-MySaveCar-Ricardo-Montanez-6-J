import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/listings/screens/create_listing_screen.dart';
import '../../features/listings/screens/listing_detail_screen.dart';
import '../../features/cart/screens/cart_screen.dart';
import '../../features/cart/screens/checkout_screen.dart'; // <--- NUEVA PANTALLA CHECKOUT
import '../../features/chat/screens/chat_screen.dart';
import '../../features/chat/screens/inbox_screen.dart';
import '../../features/profile/screens/favorites_screen.dart';
import '../../features/profile/screens/become_vendedor_screen.dart';
import '../../features/profile/screens/vendedor_dashboard_screen.dart';
import '../../features/profile/screens/order_history_screen.dart';
import 'package:mysavecar/features/admin/screens/admin_dashboard_screen.dart';

import '../../models/publicacion_model.dart';
import '../../providers/auth_provider.dart';

class AppRouter {
  static GoRouter createRouter(BuildContext context) {
    final authProvider = context.read<AuthProvider>();

    return GoRouter(
      initialLocation: '/home',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isAuthenticated = authProvider.isAuthenticated;
        final isGoingToLogin = state.matchedLocation == '/login';
        final isGoingToRegister = state.matchedLocation == '/register';

        if (!isAuthenticated && !isGoingToLogin && !isGoingToRegister) {
          return '/login';
        }
        if (isAuthenticated && (isGoingToLogin || isGoingToRegister)) {
          return '/home';
        }
        return null;
      },
      routes: [
        GoRoute(
            path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(
            path: '/register',
            builder: (context, state) => const RegisterScreen()),
        GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
        GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen()),
        GoRoute(
          path: '/crear-publicacion',
          builder: (context, state) => const CreateListingScreen(),
        ),
        GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
        GoRoute(
            path: '/inbox', builder: (context, state) => const InboxScreen()),
        GoRoute(
            path: '/favorites',
            builder: (context, state) => const FavoritesScreen()),
        GoRoute(
            path: '/become-vendedor',
            builder: (context, state) => const BecomeVendedorScreen()),
        GoRoute(
            path: '/vendedor-dashboard',
            builder: (context, state) => const VendedorDashboardScreen()),
        GoRoute(
            path: '/order-history',
            builder: (context, state) => const OrderHistoryScreen()),
        GoRoute(
          path: '/listing-detail',
          builder: (context, state) {
            final publicacion = state.extra as PublicacionModel;
            return ListingDetailScreen(publicacion: publicacion);
          },
        ),
        GoRoute(
          path: '/chat/:id',
          builder: (context, state) {
            final chatId = state.pathParameters['id']!;
            return ChatScreen(chatId: chatId);
          },
        ),
        GoRoute(
          path: '/checkout',
          builder: (context, state) {
            final publicacion = state.extra as PublicacionModel;
            return CheckoutScreen(publicacion: publicacion);
          },
        ),
        GoRoute(
          path: '/admin-dashboard',
          builder: (context, state) => const AdminDashboardScreen(),
        ),
      ],
    );
  }
}
