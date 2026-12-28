import 'package:flutter/material.dart';
import 'package:streetvault_mobile/core/constants/api_constants.dart';
import 'package:streetvault_mobile/core/services/api_client.dart';
import 'package:streetvault_mobile/models/cart.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  double _subtotal = 0;
  bool _loading = false;
  String? _error;

  List<CartItem> get items => _items;
  double get subtotal => _subtotal;
  bool get loading => _loading;
  String? get error => _error;
  int get totalQty => _items.fold(0, (s, i) => s + i.quantity);

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      final res = await ApiClient.get(ApiConstants.cart);
      final data = res['data'];
      _items = (data['items'] as List? ?? [])
          .map((e) => CartItem.fromJson(e))
          .toList();
      _subtotal = double.parse((data['subtotal'] ?? 0).toString());
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(int variantId, int quantity) async {
    await ApiClient.post(ApiConstants.cartItems, {
      'variant_id': variantId,
      'quantity': quantity,
    });
    await load();
  }

  Future<void> updateItem(int itemId, int quantity) async {
    await ApiClient.put('${ApiConstants.cartItems}/$itemId', {'quantity': quantity});
    await load();
  }

  Future<void> removeItem(int itemId) async {
    await ApiClient.delete('${ApiConstants.cartItems}/$itemId');
    await load();
  }

  void clear() {
    _items = [];
    _subtotal = 0;
    notifyListeners();
  }
}