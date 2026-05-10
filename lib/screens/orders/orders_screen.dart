import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/app_theme.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          if (orderProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!orderProvider.hasOrders) {
            return const Center(
              child: Text(
                'No orders yet',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
            );
          }

          final orders = orderProvider.orders;

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final o = orders[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                title: Text(o.id, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
                subtitle: Text(
                  '${o.items.length} items • ${o.status.name.toUpperCase()}',
                  style: const TextStyle(fontFamily: 'Poppins'),
                ),
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('\$${o.total.toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                      '${o.createdAt.toLocal()}'.split('.').first,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                onTap: () {
                  // Simple detail: show dialog with basic info
                  showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text('Order ${o.id}'),
                      content: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Status: ${o.status.name}'),
                            const SizedBox(height: 8),
                            Text('Total: \$${o.total.toStringAsFixed(2)}'),
                            const SizedBox(height: 8),
                            const Text('Items:'),
                            ...o.items.map((i) => Text('- ${i.product.title} x${i.quantity}')),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
