import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:streetvault_mobile/core/constants/api_constants.dart';
import 'package:streetvault_mobile/core/services/api_client.dart';
import 'package:streetvault_mobile/screens/orders/order_detail_screen.dart';

class PaymentScreen extends StatefulWidget {
  final int orderId;
  final double total;
  const PaymentScreen({super.key, required this.orderId, required this.total});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _method = 'bank_transfer_bca';
  File? _proof;
  bool _uploading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _proof = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (_proof == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih bukti transfer terlebih dahulu')),
      );
      return;
    }
    setState(() => _uploading = true);
    try {
      await ApiClient.uploadFile(
        ApiConstants.orderPayment(widget.orderId),
        _proof!,
        {
          'payment_method': _method,
          'payment_amount': widget.total.toString(),
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bukti pembayaran terkirim')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDetailScreen(orderId: widget.orderId),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Total: Rp ${widget.total.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 24),
          const Text('Metode Pembayaran',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _method,
            items: const [
              DropdownMenuItem(value: 'bank_transfer_bca', child: Text('Transfer BCA')),
              DropdownMenuItem(value: 'bank_transfer_mandiri', child: Text('Transfer Mandiri')),
              DropdownMenuItem(value: 'bank_transfer_bni', child: Text('Transfer BNI')),
            ],
            onChanged: (v) => setState(() => _method = v ?? 'bank_transfer_bca'),
          ),
          const SizedBox(height: 16),
          const Text('Bukti Transfer',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.image),
            label: Text(_proof == null ? 'Pilih Gambar' : 'Ganti Gambar'),
          ),
          if (_proof != null) ...[
            const SizedBox(height: 12),
            Image.file(_proof!, height: 200),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _uploading ? null : _submit,
            child: _uploading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Kirim Bukti'),
          ),
        ],
      ),
    );
  }
}