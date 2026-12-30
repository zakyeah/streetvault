import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/providers/cart_provider.dart';
import 'package:streetvault_mobile/screens/checkout/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ===== Header sama seperti Home: putih, rounded bawah, shadow =====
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
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              child: const Center(
                child: Text(
                  'Cart',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: Color(0xFF111111),
                  ),
                ),
              ),
            ),

            // ===== Konten scroll =====
            Expanded(
              child: cart.loading
                  ? const Center(child: CircularProgressIndicator())
                  : cart.items.isEmpty
                      ? const Center(child: Text('Keranjang kosong'))
                      : Column(
                          children: [
                            // Daftar item — card putih rounded
                            Expanded(
                              child: ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 16, 16, 24),
                                itemCount: cart.items.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, i) {
                                  final item = cart.items[i];
                                  final v = item.variant;
                                  final img = v?.product?.primaryImage;

                                  return Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      boxShadow: [
                                        BoxShadow(
                                          color:
                                              Colors.black.withOpacity(0.05),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Thumbnail
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: img != null
                                              ? Image.network(
                                                  'http://localhost:8000/storage/$img',
                                                  width: 72,
                                                  height: 72,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) =>
                                                      Container(
                                                    width: 72,
                                                    height: 72,
                                                    color:
                                                        const Color(0xFFF2F2F2),
                                                    child: const Icon(
                                                        Icons.image,
                                                        color: Colors.grey),
                                                  ),
                                                )
                                              : Container(
                                                  width: 72,
                                                  height: 72,
                                                  color:
                                                      const Color(0xFFF2F2F2),
                                                  child: const Icon(Icons.image,
                                                      color: Colors.grey),
                                                ),
                                        ),
                                        const SizedBox(width: 12),

                                        // Info + qty
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                v?.product?.name ?? '-',
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${v?.size ?? '-'} / ${v?.color ?? '-'}',
                                                style: const TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 12),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                'Rp ${NumberFormat('#,##0', 'id_ID').format(v?.product?.price ?? 0)}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const SizedBox(height: 8),

                                              // Kontrol qty
                                              Row(
                                                children: [
                                                  _QtyButton(
                                                    icon: Icons.remove,
                                                    onTap: item.quantity > 1
                                                        ? () => cart.updateItem(
                                                            item.id,
                                                            item.quantity - 1)
                                                        : null,
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 10),
                                                    child: Text(
                                                      '${item.quantity}',
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w700),
                                                    ),
                                                  ),
                                                  _QtyButton(
                                                    icon: Icons.add,
                                                    onTap: () => cart.updateItem(
                                                        item.id,
                                                        item.quantity + 1),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Tombol hapus
                                        IconButton(
                                          icon: const Icon(
                                              Icons.delete_outline,
                                              color: Color(0xFF999999),
                                              size: 20),
                                          onPressed: () =>
                                              cart.removeItem(item.id),
                                          visualDensity:
                                              VisualDensity.compact,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),

                            // Ringkasan bawah — latar putih sampai bawah
                            Stack(
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 200,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(0x14000000),
                                        blurRadius: 16,
                                        offset: Offset(0, -4),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 16, 16, 84),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text('Subtotal',
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600)),
                                          Text(
                                            'Rp ${NumberFormat('#,##0', 'id_ID').format(cart.subtotal)}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 16),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 50,
                                        child: ElevatedButton(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const CheckoutScreen(),
                                              ),
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF111111),
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(25),
                                            ),
                                            textStyle: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          child: const Text('Checkout'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _QtyButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? Colors.grey.shade400 : const Color(0xFF111111),
        ),
      ),
    );
  }
}