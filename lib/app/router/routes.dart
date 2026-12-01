abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const onboarding = '/onboarding';

  static const dashboard = '/dashboard';
  static const products = '/products';
  static const sell = '/sell';
  static const inventory = '/inventory';
  static const more = '/more';

  static const productNew = '/products/new';
  static String product(String id) => '/products/$id';
  static String productEdit(String id) => '/products/$id/edit';

  static const inventoryMovements = '/inventory/movements';

  static const cart = '/cart';
  static const checkout = '/checkout';
  static String checkoutSuccess(String saleId) => '/checkout/success/$saleId';
  static const sales = '/sales';
  static String sale(String id) => '/sales/$id';

  static const suppliers = '/suppliers';
  static const supplierNew = '/suppliers/new';
  static String supplier(String id) => '/suppliers/$id';
  static String supplierEdit(String id) => '/suppliers/$id/edit';

  static const customers = '/customers';
  static const customerNew = '/customers/new';
  static String customer(String id) => '/customers/$id';
  static String customerEdit(String id) => '/customers/$id/edit';

  static const categories = '/categories';

  static const businessProfile = '/settings/business';
  static const userProfile = '/settings/profile';
  static const about = '/settings/about';

  static const authRoutes = {login, register, forgotPassword};
}
