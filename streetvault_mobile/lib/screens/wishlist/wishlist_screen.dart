import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/providers/wishlist_provider.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WishlistProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final wl = context.watch<WishlistProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: wl.loading
          ? const Center(child: CircularProgressIndicator())
          : wl.items.isEmpty
              ? const Center(child: Text('Belum ada produk favorit'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: wl.items.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (_, i) {
                    final item = wl.items[i];
                    final p = item['product'];
                    final img = p?['images']?.isNotEmpty == true
                        ? p['images'][0]['image_path']
                        : null;
                    return ListTile(
                      leading: img != null
                          ? CachedNetworkImage(
                              imageUrl: 'http://localhost:8000/storage/$img',
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            )
                          : Container(width: 60, height: 60, color: const Color(0xFFF5F5F5)),
                      title: Text(p?['name'] ?? '-'),
                      subtitle: Text(
                        'Rp ${NumberFormat('#,##0', 'id_ID').format(double.parse((p?['price'] ?? 0).toString()))}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => wl.remove(p['id']),
                      ),
                    );
                  },
                ),
    );
  }
}