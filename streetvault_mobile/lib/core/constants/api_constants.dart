class ApiConstants {
  // Untuk emulator Android: 10.0.2.2
  // Untuk Chrome / Windows / iOS simulator: localhost
  // Untuk device fisik: ganti dengan IP LAN komputer (mis. 192.168.1.10)
  static const String baseUrl = 'http://localhost:8000/api/v1';

  // Auth
  static const String register = '$baseUrl/auth/register';
  static const String login = '$baseUrl/auth/login';
  static const String logout = '$baseUrl/auth/logout';
  static const String me = '$baseUrl/auth/me';
  static const String profile = '$baseUrl/auth/profile';

  // Katalog
  static const String categories = '$baseUrl/categories';
  static const String products = '$baseUrl/products';
  static const String featured = '$baseUrl/products/featured';
  static String productDetail(dynamic id) => '$baseUrl/products/$id';

  // Customer
  static const String addresses = '$baseUrl/addresses';
  static const String cart = '$baseUrl/cart';
  static const String cartItems = '$baseUrl/cart/items';
  static const String wishlist = '$baseUrl/wishlist';
  static const String wishlistItems = '$baseUrl/wishlist/items';
  static const String checkout = '$baseUrl/orders/checkout';
  static const String orders = '$baseUrl/orders';
  static String orderDetail(dynamic id) => '$baseUrl/orders/$id';
  static String orderPayment(dynamic id) => '$baseUrl/orders/$id/payment';
}