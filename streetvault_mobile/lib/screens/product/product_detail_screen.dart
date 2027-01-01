import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/models/product.dart';
import 'package:streetvault_mobile/providers/cart_provider.dart';
import 'package:streetvault_mobile/providers/product_provider.dart';
import 'package:streetvault_mobile/providers/wishlist_provider.dart';
import 'package:streetvault_mobile/widgets/badge.dart';
import 'package:streetvault_mobile/widgets/top_notification.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? _product;
  ProductVariant? _selectedVariant;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await context.read<ProductProvider>().getDetail(widget.productId);
      setState(() {
        _product = p;
        _selectedVariant = p.variants.isNotEmpty ? p.variants.first : null;
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _toggleWishlist(Product p, bool isWished) async {
    final wl = context.read<WishlistProvider>();
    try {
      if (isWished) {
        await wl.remove(p.id);
        if (!mounted) return;
        TopNotification.show(
          context,
          message: 'Dihapus dari wishlist',
          icon: Icons.favorite_border,
          iconColor: const Color(0xFF777777),
        );
      } else {
        await wl.add(p.id);
        if (!mounted) return;
        TopNotification.show(
          context,
          message: 'Ditambahkan ke wishlist',
          icon: Icons.favorite,
          iconColor: Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;
      TopNotification.show(
        context,
        message: e.toString(),
        icon: Icons.error_outline,
        iconColor: Colors.red,
      );
    }
  }

  Future<void> _addToCart() async {
    if (_selectedVariant == null) return;
    try {
      await context.read<CartProvider>().addItem(_selectedVariant!.id, 1);
      if (!mounted) return;
      TopNotification.show(
        context,
        message: 'Ditambahkan ke keranjang',
        icon: Icons.shopping_bag,
      );
    } catch (e) {
      if (!mounted) return;
      TopNotification.show(
        context,
        message: e.toString(),
        icon: Icons.error_outline,
        iconColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_product == null) {
      return const Scaffold(body: Center(child: Text('Produk tidak ditemukan')));
    }
    final p = _product!;
    final wishlist = context.watch<WishlistProvider>();
    final isWished = wishlist.isWishlisted(p.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: Icon(
              isWished ? Icons.favorite : Icons.favorite_border,
              color: isWished ? Colors.red : null,
            ),
            onPressed: () => _toggleWishlist(p, isWished),
          ),
        ],
      ),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: p.primaryImage != null
                ? CachedNetworkImage(
                    imageUrl: 'http://localhost:8000/storage/${p.primaryImage}',
                    fit: BoxFit.cover,
                  )
                : Container(color: const Color(0xFFF5F5F5)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConditionBadge(type: p.conditionType),
                const SizedBox(height: 8),
                Text(p.name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                if (p.brand != null)
                  Text(p.brand!, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 12),
                Text(
                  'Rp ${NumberFormat('#,##0', 'id_ID').format(p.price)}',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800),
                ),
                if (p.conditionType == 'THRIFT' && p.conditionGrade != null) ...[
                  const SizedBox(height: 8),
                  Text('Grade: ${p.conditionGrade}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (p.conditionNote != null)
                    Text(p.conditionNote!,
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
                const SizedBox(height: 16),
                if (p.description != null) ...[
                  const Text('Deskripsi',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(p.description!),
                  const SizedBox(height: 16),
                ],
                const Text('Pilih Varian',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: p.variants.map((v) {
                    final selected = _selectedVariant?.id == v.id;
                    final disabled = v.stock <= 0;
                    return ChoiceChip(
                      label: Text(
                        '${v.size ?? '-'} / ${v.color ?? '-'} (${v.stock})',
                      ),
                      selected: selected,
                      onSelected: disabled
                          ? null
                          : (_) => setState(() => _selectedVariant = v),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: (_selectedVariant == null ||
                          _selectedVariant!.stock <= 0)
                      ? null
                      : _addToCart,
                  child: Text(_selectedVariant == null
                      ? 'Pilih varian'
                      : _selectedVariant!.stock <= 0
                          ? 'Stok habis'
                          : 'Tambah ke Keranjang'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}