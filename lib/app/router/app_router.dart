import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/authentication/presentation/providers/session_providers.dart';
import '../../features/authentication/presentation/screens/forgot_password_screen.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/onboarding_screen.dart';
import '../../features/authentication/presentation/screens/register_screen.dart';
import '../../features/authentication/presentation/screens/splash_screen.dart';
import '../../features/categories/presentation/screens/categories_screen.dart';
import '../../features/customers/presentation/screens/customer_detail_screen.dart';
import '../../features/customers/presentation/screens/customer_form_screen.dart';
import '../../features/customers/presentation/screens/customers_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/inventory/presentation/screens/inventory_screen.dart';
import '../../features/inventory/presentation/screens/movements_screen.dart';
import '../../features/products/presentation/screens/product_detail_screen.dart';
import '../../features/products/presentation/screens/product_form_screen.dart';
import '../../features/products/presentation/screens/products_screen.dart';
import '../../features/sales/presentation/screens/cart_screen.dart';
import '../../features/sales/presentation/screens/checkout_screen.dart';
import '../../features/sales/presentation/screens/checkout_success_screen.dart';
import '../../features/sales/presentation/screens/sale_detail_screen.dart';
import '../../features/sales/presentation/screens/sales_history_screen.dart';
import '../../features/sales/presentation/screens/sell_screen.dart';
import '../../features/settings/presentation/screens/about_screen.dart';
import '../../features/settings/presentation/screens/business_profile_screen.dart';
import '../../features/settings/presentation/screens/more_screen.dart';
import '../../features/settings/presentation/screens/user_profile_screen.dart';
import '../../features/suppliers/presentation/screens/supplier_detail_screen.dart';
import '../../features/suppliers/presentation/screens/supplier_form_screen.dart';
import '../../features/suppliers/presentation/screens/suppliers_screen.dart';
import 'app_shell.dart';
import 'routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Decides where a user may go based on session and business state.
String? resolveRedirect({
  required String location,
  required bool isSignedIn,
  required AsyncValue<Object?> business,
  required bool recoveringPassword,
}) {
  final isAuthRoute = Routes.authRoutes.contains(location);

  if (location == Routes.forgotPassword && recoveringPassword) return null;
  if (!isSignedIn) return isAuthRoute ? null : Routes.login;

  if (business.hasError || (business.isLoading && !business.hasValue)) {
    return location == Routes.splash ? null : Routes.splash;
  }
  if (business.value == null) {
    return location == Routes.onboarding ? null : Routes.onboarding;
  }
  if (isAuthRoute ||
      location == Routes.onboarding ||
      location == Routes.splash) {
    return Routes.dashboard;
  }
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  void notify() => refresh.value++;
  ref
    ..listen<String?>(currentUserIdProvider, (_, _) => notify())
    ..listen(currentBusinessProvider, (_, _) => notify())
    ..listen<bool>(passwordRecoveryInProgressProvider, (_, _) => notify())
    ..onDispose(refresh.dispose);

  GoRoute page(String path, Widget Function(GoRouterState state) builder) =>
      GoRoute(
        path: path,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => builder(state),
      );

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Routes.dashboard,
    refreshListenable: refresh,
    redirect: (_, state) => resolveRedirect(
      location: state.matchedLocation,
      isSignedIn: ref.read(currentUserIdProvider) != null,
      business: ref.read(currentBusinessProvider),
      recoveringPassword: ref.read(passwordRecoveryInProgressProvider),
    ),
    routes: [
      page(Routes.splash, (_) => const SplashScreen()),
      page(Routes.login, (_) => const LoginScreen()),
      page(Routes.register, (_) => const RegisterScreen()),
      page(Routes.forgotPassword, (_) => const ForgotPasswordScreen()),
      page(Routes.onboarding, (_) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.dashboard,
                builder: (_, _) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.products,
                builder: (_, _) => const ProductsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.sell, builder: (_, _) => const SellScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.inventory,
                builder: (_, _) => const InventoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.more, builder: (_, _) => const MoreScreen()),
            ],
          ),
        ],
      ),
      page(Routes.productNew, (_) => const ProductFormScreen()),
      page(
        '/products/:id',
        (s) => ProductDetailScreen(productId: s.pathParameters['id']!),
      ),
      page(
        '/products/:id/edit',
        (s) => ProductFormScreen(productId: s.pathParameters['id']),
      ),
      page(Routes.inventoryMovements, (_) => const MovementsScreen()),
      page(Routes.cart, (_) => const CartScreen()),
      page(Routes.checkout, (_) => const CheckoutScreen()),
      page(
        '/checkout/success/:id',
        (s) => CheckoutSuccessScreen(saleId: s.pathParameters['id']!),
      ),
      page(Routes.sales, (_) => const SalesHistoryScreen()),
      page(
        '/sales/:id',
        (s) => SaleDetailScreen(saleId: s.pathParameters['id']!),
      ),
      page(Routes.suppliers, (_) => const SuppliersScreen()),
      page(Routes.supplierNew, (_) => const SupplierFormScreen()),
      page(
        '/suppliers/:id',
        (s) => SupplierDetailScreen(supplierId: s.pathParameters['id']!),
      ),
      page(
        '/suppliers/:id/edit',
        (s) => SupplierFormScreen(supplierId: s.pathParameters['id']),
      ),
      page(Routes.customers, (_) => const CustomersScreen()),
      page(Routes.customerNew, (_) => const CustomerFormScreen()),
      page(
        '/customers/:id',
        (s) => CustomerDetailScreen(customerId: s.pathParameters['id']!),
      ),
      page(
        '/customers/:id/edit',
        (s) => CustomerFormScreen(customerId: s.pathParameters['id']),
      ),
      page(Routes.categories, (_) => const CategoriesScreen()),
      page(Routes.businessProfile, (_) => const BusinessProfileScreen()),
      page(Routes.userProfile, (_) => const UserProfileScreen()),
      page(Routes.about, (_) => const AboutScreen()),
    ],
  );
});
