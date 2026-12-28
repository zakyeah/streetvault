import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/providers/product_provider.dart';
import 'package:streetvault_mobile/widgets/product_card.dart';

class ExploreScreen extends StatefulWidget {
  final String? initialCategory;
  const ExploreScreen({super.key, this.initialCategory});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  String? _category;
  String? _type;
  String _sort = 'latest';

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // pastikan kategori sudah dimuat untuk dropdown
      final pp = context.read<ProductProvider>();
      if (pp.categories.isEmpty) {
        pp.loadHome();
      }
      _apply();
    });
  }

  void _apply() {
    context.read<ProductProvider>().loadProducts(
          search: _search.text,
          category: _category,
          type: _type,
          sort: _sort,
        );
  }

  @override
  Widget build(BuildContext context) {
    final pp = context.watch<ProductProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _search,
                  decoration: const InputDecoration(
                    hintText: 'Cari produk...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (_) => _apply(),
                ),
                const SizedBox(height: 12),

                // Filter kategori
                DropdownButtonFormField<String>(
                  value: _category,
                  isExpanded: true,
                  decoration: const InputDecoration(hintText: 'Kategori'),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('Semua Kategori'),
                    ),
                    ...pp.categories.map(
                      (c) => DropdownMenuItem<String>(
                        value: c.slug,
                        child: Text(c.name),
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() => _category = v);
                    _apply();
                  },
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _type,
                        isExpanded: true,
                        decoration: const InputDecoration(hintText: 'Tipe'),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Semua')),
                          DropdownMenuItem(value: 'NEW', child: Text('NEW')),
                          DropdownMenuItem(value: 'THRIFT', child: Text('THRIFT')),
                        ],
                        onChanged: (v) {
                          setState(() => _type = v);
                          _apply();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _sort,
                        isExpanded: true,
                        decoration: const InputDecoration(hintText: 'Sort'),
                        items: const [
                          DropdownMenuItem(value: 'latest', child: Text('Terbaru')),
                          DropdownMenuItem(value: 'price_asc', child: Text('Harga ↑')),
                          DropdownMenuItem(value: 'price_desc', child: Text('Harga ↓')),
                        ],
                        onChanged: (v) {
                          setState(() => _sort = v ?? 'latest');
                          _apply();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: pp.loading
                ? const Center(child: CircularProgressIndicator())
                : pp.products.isEmpty
                    ? const Center(child: Text('Tidak ada produk'))
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.62,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: pp.products.length,
                        itemBuilder: (_, i) => ProductCard(product: pp.products[i]),
                      ),
          ),
        ],
      ),
    );
  }
}