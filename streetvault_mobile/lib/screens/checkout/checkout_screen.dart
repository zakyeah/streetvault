import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/core/constants/api_constants.dart';
import 'package:streetvault_mobile/core/services/api_client.dart';
import 'package:streetvault_mobile/models/address.dart';
import 'package:streetvault_mobile/providers/cart_provider.dart';
import 'package:streetvault_mobile/providers/order_provider.dart';
import 'package:streetvault_mobile/screens/payment/payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  List<Address> _addresses = [];
  Address? _selected;
  final _notes = TextEditingController();
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    try {
      final res = await ApiClient.get(ApiConstants.addresses);
      setState(() {
        _addresses = (res['data'] as List)
            .map((e) => Address.fromJson(e))
            .toList();
        _selected = _addresses.isNotEmpty ? _addresses.first : null;
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _addAddress() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final addr = TextEditingController();
    final city = TextEditingController();
    final prov = TextEditingController();
    final postal = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Alamat'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Nama Penerima')),
              TextField(controller: phone, decoration: const InputDecoration(labelText: 'Telepon')),
              TextField(controller: addr, decoration: const InputDecoration(labelText: 'Alamat Lengkap')),
              TextField(controller: city, decoration: const InputDecoration(labelText: 'Kota')),
              TextField(controller: prov, decoration: const InputDecoration(labelText: 'Provinsi')),
              TextField(controller: postal, decoration: const InputDecoration(labelText: 'Kode Pos')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan')),
        ],
      ),
    );

    if (ok == true) {
      await ApiClient.post(ApiConstants.addresses, {
        'recipient_name': name.text,
        'phone': phone.text,
        'full_address': addr.text,
        'city': city.text,
        'province': prov.text,
        'postal_code': postal.text,
        'is_default': _addresses.isEmpty,
      });
      await _loadAddresses();
    }
  }

  Future<void> _submit() async {
    if (_selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih alamat terlebih dahulu')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final order = await context
          .read<OrderProvider>()
          .checkout(_selected!.id, _notes.text);
      if (!mounted) return;
      context.read<CartProvider>().clear();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentScreen(orderId: order.id, total: order.totalAmount),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Alamat Pengiriman',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    TextButton(
                      onPressed: _addAddress,
                      child: const Text('+ Tambah'),
                    ),
                  ],
                ),
                if (_addresses.isEmpty)
                  const Text('Belum ada alamat')
                else
                  ..._addresses.map((a) => RadioListTile<int>(
                        value: a.id,
                        groupValue: _selected?.id,
                        onChanged: (_) => setState(() => _selected = a),
                        title: Text(a.recipientName),
                        subtitle: Text('${a.fullAddress}, ${a.city}'),
                      )),
                const SizedBox(height: 16),
                const Text('Catatan',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                TextField(
                  controller: _notes,
                  decoration: const InputDecoration(hintText: 'Catatan untuk penjual'),
                ),
                const SizedBox(height: 24),
                const Text('Ringkasan',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ...cart.items.map((it) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${it.variant?.product?.name} (${it.quantity}x)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            'Rp ${NumberFormat('#,##0', 'id_ID').format(it.lineTotal)}',
                          ),
                        ],
                      ),
                    )),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal'),
                    Text(
                      'Rp ${NumberFormat('#,##0', 'id_ID').format(cart.subtotal)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Buat Pesanan'),
                ),
              ],
            ),
    );
  }
}