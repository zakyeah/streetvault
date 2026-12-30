import 'package:flutter/material.dart';
import 'package:streetvault_mobile/core/constants/api_constants.dart';
import 'package:streetvault_mobile/core/services/api_client.dart';
import 'package:streetvault_mobile/models/product.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _featured = [];
  List<Product> _products = [];
  List<CategoryInfo> _categories = [];
  bool _loading = false;
  String? _error;

  List<Product> get featured => _featured;
  List<Product> get products => _products;
  List<CategoryInfo> get categories => _categories;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadHome() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final catRes = await ApiClient.get(ApiConstants.categories, auth: false);
      _categories = (catRes['data'] as List)
          .map((e) => CategoryInfo.fromJson(e))
          .toList();

      final featRes = await ApiClient.get(ApiConstants.featured, auth: false);
      _featured = (featRes['data'] as List)
          .map((e) => Product.fromJson(e))
          .toList();

      final prodRes = await ApiClient.get(ApiConstants.products, auth: false);
      final data = prodRes['data'];
      final list = (data is Map && data['data'] is List)
          ? data['data'] as List
          : (data as List? ?? []);
      _products = list.map((e) => Product.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadProducts({
    String? search,
    String? category,
    String? type,
    String? sort,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final params = <String, String>{};
      if (search != null && search.isNotEmpty) params['search'] = search;
      if (category != null && category.isNotEmpty) params['category'] = category;
      if (type != null && type.isNotEmpty) params['type'] = type;
      if (sort != null && sort.isNotEmpty) params['sort'] = sort;

      final uri =
          Uri.parse(ApiConstants.products).replace(queryParameters: params);
      final res = await ApiClient.get(uri.toString(), auth: false);
      final data = res['data'];
      final list = (data is Map && data['data'] is List)
          ? data['data'] as List
          : (data as List? ?? []);
      _products = list.map((e) => Product.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Live search suggestion: ambil maks 5 produk dari backend
  Future<List<Product>> searchSuggestions(String query) async {
    if (query.trim().isEmpty) return const [];
    try {
      final uri = Uri.parse(ApiConstants.products).replace(queryParameters: {
        'search': query.trim(),
        'per_page': '5',
      });
      final res = await ApiClient.get(uri.toString(), auth: false);
      final data = res['data'];
      final list = (data is Map && data['data'] is List)
          ? data['data'] as List
          : (data as List? ?? []);
      return list.map((e) => Product.fromJson(e)).take(5).toList();
    } catch (_) {
      return const [];
    }
  }

  /// Popular searches: dari data yang tersedia (kategori + brand unik)
  List<String> get popularSearches {
    final result = <String>{};
    for (final c in _categories) {
      result.add(c.name);
    }
    for (final p in _products) {
      if (p.brand != null && p.brand!.trim().isNotEmpty) {
        result.add(p.brand!.trim());
      }
    }
    return result.take(6).toList();
  }

  /// Brand suggestions dari data produk
  List<String> brandSuggestions(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final brands = <String>{};
    for (final p in _products) {
      final b = p.brand?.trim();
      if (b != null && b.isNotEmpty && b.toLowerCase().contains(q)) {
        brands.add(b);
      }
    }
    return brands.take(5).toList();
  }

  /// Category suggestions dari data kategori
  List<CategoryInfo> categorySuggestions(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _categories
        .where((c) => c.name.toLowerCase().contains(q))
        .take(5)
        .toList();
  }

  Future<Product> getDetail(dynamic id) async {
    final res = await ApiClient.get(ApiConstants.productDetail(id), auth: false);
    return Product.fromJson(res['data']);
  }
}