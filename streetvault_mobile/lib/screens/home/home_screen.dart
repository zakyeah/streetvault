import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/core/theme/app_theme.dart';
import 'package:streetvault_mobile/providers/navigation_provider.dart';
import 'package:streetvault_mobile/providers/product_provider.dart';
import 'package:streetvault_mobile/widgets/product_card.dart';
import 'package:streetvault_mobile/widgets/skeleton.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController();
  Timer? _bannerTimer;
  int _bannerIndex = 0;

  final List<String> _banners = const [
    'assets/images/banner1.jpg',
    'assets/images/banner2.jpg',
    'assets/images/banner3.jpg',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadHome();
    });
    _startBannerTimer();
  }

  void _startBannerTimer() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_bannerController.hasClients) return;
      final next = (_bannerIndex + 1) % _banners.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  String _categoryIconAsset(String slug) {
    switch (slug) {
      case 't-shirts':
        return 'assets/icons/tshirt.svg';
      case 'hoodies':
        return 'assets/icons/hoodie.svg';
      case 'jackets':
        return 'assets/icons/jacket.svg';
      case 'pants':
        return 'assets/icons/pants.svg';
      case 'accessories':
        return 'assets/icons/accessories.svg';
      case 'vintage-thrift':
        return 'assets/icons/vintage.svg';
      default:
        return 'assets/icons/tshirt.svg';
    }
  }

  Widget _buildHomeSkeleton() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: ShimmerBox(
            height: 170,
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
        ),
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: ShimmerBox(width: 90, height: 16),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 5,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (_, i) => StaggeredItem(
              index: i,
              child: Column(
                children: const [
                  ShimmerBox(
                    width: 56,
                    height: 56,
                    borderRadius: BorderRadius.all(Radius.circular(28)),
                  ),
                  SizedBox(height: 6),
                  ShimmerBox(width: 48, height: 10),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: ShimmerBox(width: 90, height: 16),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.52,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
            ),
            itemCount: 4,
            itemBuilder: (_, i) => StaggeredItem(
              index: i,
              child: const ProductCardSkeleton(),
            ),
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pp = context.watch<ProductProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ===== HEADER TETAP: logo + shadow =====
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Image.asset(
                'assets/images/logo-streetvault4.png',
                height: 30,
                fit: BoxFit.contain,
              ),
            ),

            // ===== KONTEN SCROLL =====
            Expanded(
              child: FadeInSwitcher(
                loading: pp.loading,
                skeleton: _buildHomeSkeleton(),
                child: RefreshIndicator(
                  onRefresh: () => pp.loadHome(),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      const SizedBox(height: 16),

                      // BANNER AUTO-SLIDE
                      SizedBox(
                        height: 170,
                        child: PageView.builder(
                          controller: _bannerController,
                          itemCount: _banners.length,
                          onPageChanged: (i) =>
                              setState(() => _bannerIndex = i),
                          itemBuilder: (_, i) {
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.asset(
                                  _banners[i],
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: AppTheme.black,
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.image,
                                      color: Colors.white54,
                                      size: 48,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _banners.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: _bannerIndex == i ? 18 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: _bannerIndex == i
                                  ? AppTheme.black
                                  : const Color(0xFFCCCCCC),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // KATEGORI
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text('Kategori',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 96,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: pp.categories.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 16),
                          itemBuilder: (_, i) {
                            final c = pp.categories[i];
                            return GestureDetector(
                              onTap: () {
                                context
                                    .read<NavigationProvider>()
                                    .openExplore(category: c.slug);
                              },
                              child: SizedBox(
                                width: 72,
                                child: Column(
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                        border: Border.all(
                                          color: const Color(0xFFE0E0E0),
                                          width: 1,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: SvgPicture.asset(
                                        _categoryIconAsset(c.slug),
                                        width: 28,
                                        height: 28,
                                        colorFilter: const ColorFilter.mode(
                                          AppTheme.black,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      c.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.black,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 24),

                      // FEATURED
                      if (pp.featured.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text('Featured',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 290,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: pp.featured.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, i) => SizedBox(
                              width: 150,
                              child: ProductCard(product: pp.featured[i]),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // PRODUK TERBARU
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text('Produk Terbaru',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.52,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: pp.products.length,
                          itemBuilder: (_, i) =>
                              ProductCard(product: pp.products[i]),
                        ),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}