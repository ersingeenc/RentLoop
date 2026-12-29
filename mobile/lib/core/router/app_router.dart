import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/address.dart';
import '../../models/auth_user.dart';
import '../../providers/session_provider.dart';
import '../../screens/admin/admin_categories_screen.dart';
import '../../screens/admin/admin_users_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/profile/addresses_screen.dart';
import '../../screens/notifications/notifications_screen.dart';
import '../../screens/catalog/search_screen.dart';
import '../../screens/reservation/availability_screen.dart';
import '../../screens/reservation/reservation_detail_screen.dart';

import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/catalog/product_detail_screen.dart';
import '../../screens/catalog/product_list_screen.dart';
import '../../screens/catalog/create_product_screen.dart';
import '../../screens/catalog/favorites_screen.dart';
import '../../screens/reservation/create_reservation_screen.dart';
import '../../screens/reservation/my_reservations_screen.dart';
import '../../screens/home/home_screen.dart';

bool _allowed(String path, AuthUser user) {
  if (path == '/admin/categories') return user.managesCategories;
  if (path == '/admin/users') return user.managesUsers;
  if (path.startsWith('/profile/addresses')) return user.can('ADDRESS_SELF');
  if (path.startsWith('/profile')) return user.can('PROFILE_SELF');
  if (path == '/notifications') return user.can('NOTIFICATION_SELF');
  if (path == '/favorites') return user.can('FAVORITE_SELF');
  if (path.startsWith('/reservations'))
    return user.can('RESERVATION_PARTY_READ');
  if (path.endsWith('/calendar')) return user.can('PRODUCT_OWN_WRITE');
  if (path.endsWith('/reserve')) return user.can('RESERVATION_CREATE');
  if (path == '/products/new') return user.canList;
  return path == '/' || user.can('CATALOG_READ');
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    redirect: (context, state) {
      final user = ref.read(sessionProvider);
      final path = state.uri.path;
      final public = path == '/login' || path == '/register';
      if (user == null) return public ? null : '/login';
      if (public || !_allowed(path, user)) return '/';
      for (final id in state.pathParameters.values) {
        if ((int.tryParse(id) ?? 0) <= 0) return '/';
      }
      return null;
    },
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => LoginScreen(
          initialEmail: state.extra is String ? state.extra as String : null,
        ),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/products',
        name: 'products',
        builder: (context, state) => ProductListScreen(
          categoryId: int.tryParse(
            state.uri.queryParameters['categoryId'] ?? '',
          ),
          categoryName: state.uri.queryParameters['categoryName'] ?? 'Ürünler',
        ),
      ),
      GoRoute(
        path: '/favorites',
        name: 'favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/reservations',
        name: 'reservations',
        builder: (context, state) => MyReservationsScreen(
          initialTab: int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/products/:productId/reserve',
        name: 'create-reservation',
        builder: (context, state) => CreateReservationScreen(
          productId: int.parse(state.pathParameters['productId']!),
        ),
      ),
      GoRoute(
        path: '/products/new',
        name: 'create-product',
        builder: (context, state) => const CreateProductScreen(),
      ),
      GoRoute(
        path: '/products/:productId',
        name: 'product-detail',
        builder: (context, state) => ProductDetailScreen(
          productId: int.parse(state.pathParameters['productId']!),
        ),
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        name: 'edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/addresses',
        name: 'addresses',
        builder: (context, state) => const AddressesScreen(),
      ),
      GoRoute(
        path: '/profile/addresses/form',
        name: 'address-form',
        builder: (context, state) => AddressFormScreen(
          address: state.extra is Address ? state.extra as Address : null,
        ),
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/reservations/:id',
        name: 'reservation-detail',
        builder: (context, state) =>
            ReservationDetailScreen(int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/owner/products/:id/calendar',
        name: 'calendar',
        builder: (context, state) =>
            AvailabilityScreen(int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/admin/categories',
        name: 'admin-categories',
        builder: (context, state) => const AdminCategoriesScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        name: 'admin-users',
        builder: (context, state) => const AdminUsersScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
  ref.listen(sessionProvider, (previous, next) {
    if (previous?.id != next?.id ||
        previous?.permissions.join(',') != next?.permissions.join(',')) {
      router.refresh();
    }
  });
  ref.onDispose(router.dispose);
  return router;
});
