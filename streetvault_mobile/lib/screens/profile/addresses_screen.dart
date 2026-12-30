import 'package:flutter/material.dart';
import 'package:streetvault_mobile/core/constants/api_constants.dart';
import 'package:streetvault_mobile/core/services/api_client.dart';
import 'package:streetvault_mobile/models/address.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  List<Address> _addresses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.get(ApiConstants.addresses);
      _addresses = (res['data'] as List)
          .map((e) => Address.fromJson(e))
          .toList();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _delete(Address a) async {
    if (!confirmDelete()) return;
    try {
      await ApiClient.delete('${ApiConstants.addresses}/${a.id}');
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  bool confirmDelete() {
    return true; // sederhana: langsung hapus; bisa ganti dengan dialog konfirmasi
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
      try {
        await ApiClient.post(ApiConstants.addresses, {
          'recipient_name': name.text,
          'phone': phone.text,
          'full_address': addr.text,
          'city': city.text,
          'province': prov.text,
          'postal_code': postal.text,
          'is_default': _addresses.isEmpty,
        });
        _load();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text('My Addresses'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF111111),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addAddress,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _addresses.isEmpty
              ? const Center(child: Text('Belum ada alamat'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _addresses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final a = _addresses[i];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(a.recipientName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                    if (a.isDefault) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF111111),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: const Text('Utama',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10)),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(a.phone,
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey)),
                                const SizedBox(height: 4),
                                Text(
                                  '${a.fullAddress}, ${a.city}, ${a.province} ${a.postalCode}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Color(0xFF999999)),
                            onPressed: () => _delete(a),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}