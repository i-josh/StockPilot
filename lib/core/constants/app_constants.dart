abstract final class AppConstants {
  static const appName = 'StockPilot';
  static const appVersion = '0.1.0';
  static const productImagesBucket = 'product-images';
  static const signedUrlExpirySeconds = 60 * 60;
  static const recentItemsLimit = 5;
  static const historyLimit = 100;
  static const maxImageDimension = 1200.0;
}

abstract final class CacheKeys {
  static const products = 'products';
  static const categories = 'categories';
}
