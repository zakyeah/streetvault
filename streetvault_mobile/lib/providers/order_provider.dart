import 'package:flutter/material.dart';
import 'package:streetvault_mobile/core/constants/api_constants.dart';
import 'package:streetvault_mobile/core/services/api_client.dart';
import 'package:streetvault_mobile/models/order.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];
  bool _loading = false;

  List<Order> get orders => _orders;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      final res = await ApiClient.get(ApiConstants.orders);
      final data = res['data'];
      final list = (data is Map && data['data'] is List)
          ? data['data'] as List
          : (data as List? ?? []);
      _orders = list.map((e) => Order.fromJson(e)).toList();
    } catch (_) {}
    _loading = false;
    notifyListeners();
  }

  Future<Order> checkout(int addressId, String? notes) async {
    final res = await ApiClient.post(ApiConstants.checkout, {
      'address_id': addressId,
      'notes': notes,
    });
    return Order.fromJson(res['data']);
  }

  Future<Order> getDetail(int id) async {
    final res = await ApiClient.get(ApiConstants.orderDetail(id));
    return Order.fromJson(res['data']);
  }
}