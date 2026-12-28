import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/core/theme/app_theme.dart';
import 'package:streetvault_mobile/providers/auth_provider.dart';
import 'package:streetvault_mobile/screens/auth/login_screen.dart';
import 'package:streetvault_mobile/screens/orders/orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppTheme.lightGrey,
                  child: Text(
                    (user?.name ?? '?')[0].toUpperCase(),
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 12),
                Text(user?.name ?? '-',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text(user?.email ?? '-',
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Pesanan Saya'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrdersScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}