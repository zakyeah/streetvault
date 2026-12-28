import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/providers/order_provider.dart';
import 'package:streetvault_mobile/screens/orders/order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final op = context.watch<OrderProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: op.loading
          ? const Center(child: CircularProgressIndicator())
          : op.orders.isEmpty
              ? const Center(child: Text('Belum ada pesanan'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: op.orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final o = op.orders[i];
                    return Card(
                      child: ListTile(
                        title: Text(o.orderCode,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${o.orderStatus} • ${o.paymentStatus}'),
                            Text('Rp ${NumberFormat('#,##0', 'id_ID').format(o.totalAmount)}'),
                            Text(DateFormat('dd MMM yyyy').format(o.createdAt)),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrderDetailScreen(orderId: o.id),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}