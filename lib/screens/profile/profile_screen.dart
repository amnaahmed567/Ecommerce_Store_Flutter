import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final orders = context.watch<OrderProvider>().orders;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: AppTheme.primaryColor,
                    child: Text(
                      auth.user?.name.substring(0, 1).toUpperCase() ?? 'G',
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    auth.user?.name ?? 'Guest User',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    auth.user?.email ?? 'Not signed in',
                    style: const TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on),
                title: const Text('Shipping Address'),
                subtitle: Text(auth.user?.addresses.isNotEmpty == true
                  ? (auth.user!.addresses.first['label'] ?? auth.user!.addresses.first['address'] ?? 'Address')
                  : 'No address provided'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    // quick profile edit placeholder
                    final success = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Edit name'),
                        content: TextFormField(initialValue: auth.user?.name ?? ''),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
                        ],
                      ),
                    );
                    if (success == true) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved (demo)')));
                      }
                    }
                  },
                ),
              ),
            ),

            const SizedBox(height: 18),

            const Text('Recent Orders', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),

            if (orders.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('You have no orders yet.', style: TextStyle(fontFamily: 'Poppins'))),
              )
            else
              Column(
                children: orders.take(5).map((o) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(o.id, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
                      subtitle: Text('${o.items.length} items • ${o.status.name}'),
                      trailing: Text('\$${o.total.toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.w700)),
                      onTap: () {
                        showDialog<void>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text('Order ${o.id}'),
                            content: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Placed: ${o.createdAt.toLocal()}'),
                                  const SizedBox(height: 8),
                                  Text('Total: \$${o.total.toStringAsFixed(2)}'),
                                  const SizedBox(height: 8),
                                  const Text('Items:'),
                                  ...o.items.map((i) => Text('- ${i.product.title} x${i.quantity}')),
                                ],
                              ),
                            ),
                            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              ),

            const SizedBox(height: 24),

            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
                onPressed: () {
                  context.read<AuthProvider>().signOut();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Signed out')));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
