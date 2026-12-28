import 'package:flutter/material.dart';
import 'package:streetvault_mobile/core/constants/api_constants.dart';
import 'package:streetvault_mobile/core/services/api_client.dart';

class WishlistProvider extends ChangeNotifier {
  List<dynamic> _items = [];
  bool _loading = false;

  List<dynamic> get items => _items;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      final res = await ApiClient.get(ApiConstants.wishlist);
      _items = res['data'] as List? ?? [];
    } catch (_) {}
    _loading = false;
    notifyListeners();
  }

  Future<void> add(int productId) async {
    await ApiClient.post(ApiConstants.wishlistItems, {'product_id': productId});
    await load();
  }

  Future<void> remove(int productId) async {
    await ApiClient.delete('${ApiConstants.wishlistItems}/$productId');
    await load();
  }

  bool isWishlisted(int productId) =>
      _items.any((e) => e['product_id'] == productId);
}