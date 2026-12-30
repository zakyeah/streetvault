import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/core/services/search_history_service.dart';
import 'package:streetvault_mobile/core/theme/app_theme.dart';
import 'package:streetvault_mobile/models/product.dart';
import 'package:streetvault_mobile/providers/product_provider.dart';
import 'package:streetvault_mobile/screens/product/product_detail_screen.dart';
import 'package:streetvault_mobile/widgets/product_card.dart';

class ExploreScreen extends StatefulWidget {
  final String? initialCategory;
  const ExploreScreen({super.key, this.initialCategory});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;

  String? _category;
  String? _type;
  String _sort = 'latest';

  List<Product> _productSuggestions = [];
  List<String> _recent = [];
  bool _loadingSuggestions = false;
  bool _showPanel = false;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;

    _focusNode.addListener(() {
      setState(() {
        _showPanel = _focusNode.hasFocus || _search.text.trim().isNotEmpty;
      });
    });

    _search.addListener(_onSearchChanged);
    _loadRecent();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pp = context.read<ProductProvider>();
      if (pp.categories.isEmpty) {
        pp.loadHome();
      }
      _apply();
    });
  }

  Future<void> _loadRecent() async {
    final list = await SearchHistoryService.getHistory();
    if (mounted) setState(() => _recent = list);
  }

  void _onSearchChanged() {
    final q = _search.text.trim();
    setState(() {
      _showPanel = _focusNode.hasFocus || q.isNotEmpty;
    });

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      if (q.isEmpty) {
        if (mounted) {
          setState(() {
            _productSuggestions = [];
            _loadingSuggestions = false;
          });
        }
        return;
      }
      setState(() => _loadingSuggestions = true);
      final pp = context.read<ProductProvider>();
      final results = await pp.searchSuggestions(q);
      if (!mounted) return;
      setState(() {
        _productSuggestions = results;
        _loadingSuggestions = false;
      });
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

  Future<void> _submitSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    await SearchHistoryService.add(q);
    await _loadRecent();
    _search.text = q;
    _search.selection = TextSelection.fromPosition(
      TextPosition(offset: _search.text.length),
    );
    _category = null;
    _type = null;
    _sort = 'latest';
    _apply();
    if (mounted) {
      setState(() {
        _showPanel = false;
        _productSuggestions = [];
      });
      _focusNode.unfocus();
    }
  }

  Future<void> _openProduct(Product p) async {
    await SearchHistoryService.add(
      _search.text.trim().isEmpty ? p.name : _search.text.trim(),
    );
    await _loadRecent();
    if (!mounted) return;
    setState(() => _showPanel = false);
    _focusNode.unfocus();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(productId: p.id),
      ),
    );
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final pp = context.watch<ProductProvider>();
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Filter',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  const Text('Kategori',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _category,
                    isExpanded: true,
                    decoration: InputDecoration(
                      hintText: 'Semua Kategori',
                      filled: true,
                      fillColor: const Color(0xFFF2F2F2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Semua Kategori'),
                      ),
                      ...pp.categories.map((c) => DropdownMenuItem<String>(
                            value: c.slug,
                            child: Text(c.name),
                          )),
                    ],
                    onChanged: (v) => setSheetState(() => _category = v),
                  ),
                  const SizedBox(height: 16),
                  const Text('Tipe',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _type,
                    isExpanded: true,
                    decoration: InputDecoration(
                      hintText: 'Semua',
                      filled: true,
                      fillColor: const Color(0xFFF2F2F2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                    ),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Semua')),
                      DropdownMenuItem(value: 'NEW', child: Text('NEW')),
                      DropdownMenuItem(value: 'THRIFT', child: Text('THRIFT')),
                    ],
                    onChanged: (v) => setSheetState(() => _type = v),
                  ),
                  const SizedBox(height: 16),
                  const Text('Urutkan',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _sort,
                    isExpanded: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF2F2F2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'latest', child: Text('Terbaru')),
                      DropdownMenuItem(value: 'price_asc', child: Text('Harga ↑')),
                      DropdownMenuItem(value: 'price_desc', child: Text('Harga ↓')),
                    ],
                    onChanged: (v) =>
                        setSheetState(() => _sort = v ?? 'latest'),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setSheetState(() {
                              _category = null;
                              _type = null;
                              _sort = 'latest';
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _apply();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF111111),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text('Terapkan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.removeListener(_onSearchChanged);
    _search.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pp = context.watch<ProductProvider>();
    final query = _search.text.trim();
    final brandSuggestions = pp.brandSuggestions(query);
    final popular = pp.popularSearches;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // ===== Header + konten =====
            Column(
              children: [
                // ===== HEADER: putih, rounded bawah, shadow =====
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F7FB),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Row(
                            children: [
                              // Lingkaran hitam + ikon search
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: AppTheme.black,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.search,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _search,
                                  focusNode: _focusNode,
                                  decoration: const InputDecoration(
                                    hintText: 'Cari produk...',
                                    hintStyle: TextStyle(
                                      color: Color(0xFF999999),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding:
                                        EdgeInsets.symmetric(horizontal: 12),
                                  ),
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: _submitSearch,
                                ),
                              ),
                              if (query.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.close,
                                      size: 20, color: Color(0xFF777777)),
                                  onPressed: () {
                                    _search.clear();
                                    setState(() {
                                      _productSuggestions = [];
                                    });
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: _openFilterSheet,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F7FB),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.tune,
                            color: AppTheme.black,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ===== Grid produk =====
                Expanded(
                  child: pp.loading
                      ? const Center(child: CircularProgressIndicator())
                      : pp.products.isEmpty
                          ? const Center(child: Text('Tidak ada produk'))
                          : GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.62,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 16,
                              ),
                              itemCount: pp.products.length,
                              itemBuilder: (_, i) =>
                                  ProductCard(product: pp.products[i]),
                            ),
                ),
              ],
            ),

            // ===== Panel suggestion overlay, diturunkan sedikit =====
            if (_showPanel)
              Positioned(
                left: 16,
                right: 16,
                top: 96, // turun dari 72 → 96 agar tidak mepet search
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 420),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Recent searches
                      if (_recent.isNotEmpty && query.isEmpty) ...[
                        Row(
                          children: [
                            const Text('Recent Searches',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700)),
                            const Spacer(),
                            TextButton(
                              onPressed: () async {
                                await SearchHistoryService.clear();
                                await _loadRecent();
                              },
                              child: const Text('Hapus semua',
                                  style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                        ..._recent.map((r) => ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.history,
                                  size: 20, color: Color(0xFF777777)),
                              title: Text(r,
                                  style: const TextStyle(fontSize: 14)),
                              trailing: IconButton(
                                icon: const Icon(Icons.close,
                                    size: 18, color: Color(0xFF999999)),
                                onPressed: () async {
                                  await SearchHistoryService.remove(r);
                                  await _loadRecent();
                                },
                              ),
                              onTap: () => _submitSearch(r),
                            )),
                        const Divider(height: 24),
                      ],

                      // Popular searches
                      if (query.isEmpty && popular.isNotEmpty) ...[
                        const Text('Popular Searches',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: popular
                              .map((p) => ActionChip(
                                    label: Text(p),
                                    onPressed: () => _submitSearch(p),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Brand suggestions
                      if (query.isNotEmpty && brandSuggestions.isNotEmpty) ...[
                        const Text('Merek',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: brandSuggestions
                              .map((b) => ActionChip(
                                    label: Text(b),
                                    onPressed: () => _submitSearch(b),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Product suggestions
                      if (query.isNotEmpty) ...[
                        const Text('Produk',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        if (_loadingSuggestions)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                                child: CircularProgressIndicator(strokeWidth: 2)),
                          )
                        else if (_productSuggestions.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: Text(
                                'Produk tidak ditemukan',
                                style: TextStyle(
                                    color: Color(0xFF777777), fontSize: 13),
                              ),
                            ),
                          )
                        else
                          ..._productSuggestions.map((p) => ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: p.primaryImage != null
                                      ? Image.network(
                                          'http://localhost:8000/storage/${p.primaryImage}',
                                          width: 44,
                                          height: 44,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                            width: 44,
                                            height: 44,
                                            color: const Color(0xFFF2F2F2),
                                            child: const Icon(Icons.image,
                                                size: 20, color: Colors.grey),
                                          ),
                                        )
                                      : Container(
                                          width: 44,
                                          height: 44,
                                          color: const Color(0xFFF2F2F2),
                                          child: const Icon(Icons.image,
                                              size: 20, color: Colors.grey),
                                        ),
                                ),
                                title: Text(p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                  'Rp ${p.price.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onTap: () => _openProduct(p),
                              )),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}