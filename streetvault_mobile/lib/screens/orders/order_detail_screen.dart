import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/models/order.dart';
import 'package:streetvault_mobile/providers/order_provider.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Order? _order;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final o = await context.read<OrderProvider>().getDetail(widget.orderId);
      setState(() => _order = o);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_order == null) {
      return const Scaffold(body: Center(child: Text('Order tidak ditemukan')));
    }
    final o = _order!;

    return Scaffold(
      appBar: AppBar(title: Text(o.orderCode)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _row('Status Order', o.orderStatus),
          _row('Status Pembayaran', o.paymentStatus),
          _row('Tanggal', DateFormat('dd MMM yyyy HH:mm').format(o.createdAt)),
          const Divider(height: 32),
          const Text('Item', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...o.items.map((it) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(it.productName,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          Text(
                            '${it.productSize ?? '-'} / ${it.productColor ?? '-'} (${it.quantity}x)',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Text('Rp ${NumberFormat('#,##0', 'id_ID').format(it.subtotal)}'),
                  ],
                ),
              )),
          const Divider(height: 32),
          _row('Subtotal', 'Rp ${NumberFormat('#,##0', 'id_ID').format(o.subtotal)}'),
          _row('Ongkir', 'Rp ${NumberFormat('#,##0', 'id_ID').format(o.shippingCost)}'),
          _row(
            'Total',
            'Rp ${NumberFormat('#,##0', 'id_ID').format(o.totalAmount)}',
            bold: true,
          ),
          if (o.notes != null && o.notes!.isNotEmpty) ...[
            const Divider(height: 32),
            const Text('Catatan', style: TextStyle(fontWeight: FontWeight.w700)),
            Text(o.notes!),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value,
              style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.normal)),
        ],
      ),
    );
  }
}